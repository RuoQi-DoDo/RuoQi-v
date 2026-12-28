module timezone

import common.api
import log
import model { Context }
import model.schema_base { BaseTimeZone, BaseTimeZoneSource }
import orm
import rand
import time
import veb

// ═══ Handler ═══
@[description: '从 IANA 官方在线获取最新 tzdata，并替换当前时区数据库快照。']
@[veb.OpenApiSummary('在线同步时区数据库')]
@['/sync'; post; veb.OpenApi('sync_time_zone_metadata')]
pub fn (app &TimeZone) sync_time_zone_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	result := sync_time_zone_usecase(app, mut ctx) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '同步 IANA 时区数据库失败：${err}'
		))
	}
	return ctx.json(api.json_success(
		data: result
		msg:  '时区数据库已更新到 ${result.source.current_version}'
	))
}

fn (app &TimeZone) sync_time_zone_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[TimeZoneListResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn sync_time_zone_usecase(app &TimeZone, mut ctx Context) !TimeZoneListResp {
	app.sync_lock.lock()
	defer {
		app.sync_lock.unlock()
	}

	snapshot := sync_time_zone_domain() or {
		record_time_zone_sync_failure_repo(mut ctx, err.msg()) or {
			log.warn('记录时区数据源同步失败状态失败: ${err}')
		}
		return err
	}
	replace_time_zone_snapshot_repo(mut ctx, snapshot)!
	return find_time_zone_all_usecase(mut ctx)
}

// ═══ Domain ═══
fn sync_time_zone_domain() !IanaSnapshot {
	url := iana_data_url_from_env()
	compressed := download_iana_archive(url)!
	return parse_iana_snapshot_from_bytes(compressed, time.now())
}

// ═══ Repository ═══
fn replace_time_zone_snapshot_repo(mut ctx Context, snapshot IanaSnapshot) ! {
	mut db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	db.execute('BEGIN') or { return error('Failed to begin transaction: ${err}') }

	sql db {
		delete from BaseTimeZone where id != ''
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to clear time zone snapshot: ${err}')
	}

	for index, zone in snapshot.zones {
		record := BaseTimeZone{
			id:             rand.uuid_v7()
			sort:           index + 1
			time_zone_city: zone.zone_id
			utc_offset:     zone.offset_seconds
			summer_start:   if zone.is_dst { 1 } else { 0 }
			summer_end:     if zone.is_dst { zone.offset_seconds } else { 0 }
		}
		sql db {
			insert record into BaseTimeZone
		} or {
			db.execute('ROLLBACK') or {}
			return error('Failed to save time zone ${zone.zone_id}: ${err}')
		}
	}

	upsert_time_zone_source_repo(mut ctx, mut db, snapshot) or {
		db.execute('ROLLBACK') or {}
		return err
	}
	db.execute('COMMIT') or {
		db.execute('ROLLBACK') or {}
		return error('Failed to commit time zone sync: ${err}')
	}
}

fn upsert_time_zone_source_repo(mut ctx Context, mut db orm.DB, snapshot IanaSnapshot) ! {
	source_code := iana_source_code
	existing := sql db {
		select from BaseTimeZoneSource where code == source_code limit 1
	} or { return error('Failed to query time zone source: ${err}') }

	if existing.len > 0 {
		source_id := existing[0].id
		// vfmt off
		up_expr := {
			name == iana_source_name,
			homepage == iana_homepage,
			data_url == iana_data_url_from_env(),
			current_version == snapshot.version,
			latest_version == snapshot.version,
			timezone_count == snapshot.zones.len,
			status == u8(1),
			last_synced_at == snapshot.fetched_at,
			last_checked_at == snapshot.fetched_at,
			last_error == '',
			updater_id == ctx.svc_iam.user_id,
			updated_at == snapshot.fetched_at,
			del_flag == i8(0)
		}
		// vfmt on
		sql db {
			dynamic update BaseTimeZoneSource set up_expr where id == source_id
		} or { return error('Failed to update time zone source: ${err}') }
		return
	}

	source := BaseTimeZoneSource{
		id:              iana_source_id
		code:            iana_source_code
		name:            iana_source_name
		homepage:        iana_homepage
		data_url:        iana_data_url_from_env()
		current_version: snapshot.version
		latest_version:  snapshot.version
		timezone_count:  snapshot.zones.len
		status:          1
		last_synced_at:  snapshot.fetched_at
		last_checked_at: snapshot.fetched_at
		last_error:      ''
		updater_id:      ctx.svc_iam.user_id
		updated_at:      snapshot.fetched_at
		creator_id:      ctx.svc_iam.user_id
		created_at:      snapshot.fetched_at
		del_flag:        0
	}
	sql db {
		insert source into BaseTimeZoneSource
	} or { return error('Failed to create time zone source: ${err}') }
}

fn record_time_zone_sync_failure_repo(mut ctx Context, message string) ! {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	now := time.now()
	source_code := iana_source_code
	existing := sql db {
		select from BaseTimeZoneSource where code == source_code limit 1
	} or { return error('Failed to query time zone source: ${err}') }

	if existing.len > 0 {
		source_id := existing[0].id
		// vfmt off
		up_expr := {
			status == u8(0),
			last_checked_at == now,
			last_error == message,
			updater_id == ctx.svc_iam.user_id,
			updated_at == now
		}
		// vfmt on
		sql db {
			dynamic update BaseTimeZoneSource set up_expr where id == source_id
		} or { return error('Failed to update time zone source error: ${err}') }
		return
	}

	source := BaseTimeZoneSource{
		id:              iana_source_id
		code:            iana_source_code
		name:            iana_source_name
		homepage:        iana_homepage
		data_url:        iana_data_url_from_env()
		status:          0
		last_checked_at: now
		last_error:      message
		updater_id:      ctx.svc_iam.user_id
		updated_at:      now
		creator_id:      ctx.svc_iam.user_id
		created_at:      now
		del_flag:        0
	}
	sql db {
		insert source into BaseTimeZoneSource
	} or { return error('Failed to create time zone source error: ${err}') }
}
