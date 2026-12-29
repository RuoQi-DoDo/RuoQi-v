module timezone

import common.api
import json2 as json
import log
import model { Context }
import model.schema_base { BaseTimeZone, BaseTimeZoneSource }
import orm
import rand
import time
import veb

// ═══ Handler ═══
@[description: '按指定或当前启用的时区渠道在线同步数据，并替换时区数据库快照。']
@[veb.OpenApiSummary('在线同步时区数据库')]
@['/sync'; post; veb.OpenApi('sync_time_zone_metadata')]
pub fn (app &TimeZone) sync_time_zone_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	mut req := SyncTimeZoneReq{}
	if ctx.req.data.trim_space() != '' {
		req = json.decode[SyncTimeZoneReq](ctx.req.data) or {
			return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
		}
	}

	result := sync_time_zone_usecase(app, mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '同步时区数据库失败：${err}'
		))
	}
	return ctx.json(api.json_success(
		data: result
		msg:  '已通过 ${result.source.name} 将时区数据库更新到 ${result.source.current_version}'
	))
}

fn (app &TimeZone) sync_time_zone_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[SyncTimeZoneReq](query: false)!
	operation.response[TimeZoneListResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn sync_time_zone_usecase(app &TimeZone, mut ctx Context, req SyncTimeZoneReq) !TimeZoneListResp {
	app.sync_lock.lock()
	defer {
		app.sync_lock.unlock()
	}

	source := resolve_time_zone_source_repo(mut ctx, req.source_code) or {
		return error('无法解析时区渠道：${err}')
	}
	snapshot := sync_time_zone_domain(source) or {
		record_time_zone_sync_failure_repo(mut ctx, source, err.msg()) or {
			log.warn('记录时区渠道同步失败状态失败: ${err}')
		}
		return err
	}
	replace_time_zone_snapshot_repo(mut ctx, source, snapshot)!
	return find_time_zone_all_usecase(mut ctx)
}

// ═══ Domain ═══
fn sync_time_zone_domain(source TimeZoneSourceConfig) !TimeZoneSnapshot {
	return sync_time_zone_provider(source)
}

// ═══ DTO ═══
pub struct SyncTimeZoneReq {
	source_code string @[json: 'sourceCode'; description: '渠道编码，留空时同步当前启用渠道']
}

// ═══ Repository ═══
fn resolve_time_zone_source_repo(mut ctx Context, source_code string) !TimeZoneSourceConfig {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	if source_code != '' {
		requested_code := source_code
		rows := sql db {
			select from BaseTimeZoneSource where code == requested_code && del_flag == 0 limit 1
		} or { return error('Failed to query time zone source: ${err}') }
		if rows.len > 0 {
			return time_zone_source_config_from_row(rows[0])
		}
		if source := builtin_time_zone_source_by_code(source_code) {
			return source
		}
		return error('时区渠道不存在：${source_code}')
	}

	rows := sql db {
		select from BaseTimeZoneSource where is_active == 1 && del_flag == 0 limit 1
	} or { return error('Failed to query active time zone source: ${err}') }
	if rows.len > 0 {
		return time_zone_source_config_from_row(rows[0])
	}
	return default_time_zone_source_config()
}

fn replace_time_zone_snapshot_repo(mut ctx Context, source TimeZoneSourceConfig, snapshot TimeZoneSnapshot) ! {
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

	upsert_time_zone_source_repo(mut ctx, mut db, source, snapshot) or {
		db.execute('ROLLBACK') or {}
		return err
	}
	db.execute('COMMIT') or {
		db.execute('ROLLBACK') or {}
		return error('Failed to commit time zone sync: ${err}')
	}
}

fn upsert_time_zone_source_repo(mut ctx Context, mut db orm.DB, source TimeZoneSourceConfig, snapshot TimeZoneSnapshot) ! {
	source_code := source.code
	existing := sql db {
		select from BaseTimeZoneSource where code == source_code limit 1
	} or { return error('Failed to query time zone source: ${err}') }

	if existing.len > 0 {
		source_id := existing[0].id
		deactivate_other_time_zone_sources_repo(mut ctx, mut db, source_id, snapshot.fetched_at)!

		// vfmt off
		up_expr := {
			provider == source.provider,
			name == source.name,
			homepage == source.homepage,
			data_url == source.data_url,
			current_version == snapshot.version,
			latest_version == snapshot.version,
			timezone_count == snapshot.zones.len,
			status == u8(1),
			is_active == u8(1),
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

	deactivate_other_time_zone_sources_repo(mut ctx, mut db, '', snapshot.fetched_at)!
	record := BaseTimeZoneSource{
		id:              if source.id == '' { rand.uuid_v7() } else { source.id }
		code:            source.code
		provider:        source.provider
		name:            source.name
		homepage:        source.homepage
		data_url:        source.data_url
		current_version: snapshot.version
		latest_version:  snapshot.version
		timezone_count:  snapshot.zones.len
		status:          1
		is_active:       1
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
		insert record into BaseTimeZoneSource
	} or { return error('Failed to create time zone source: ${err}') }
}

fn deactivate_other_time_zone_sources_repo(mut ctx Context, mut db orm.DB, keep_id string, now time.Time) ! {
	sources := sql db {
		select from BaseTimeZoneSource where is_active == 1 && del_flag == 0
	} or { return error('Failed to query active time zone sources: ${err}') }

	for source in sources {
		if source.id == keep_id {
			continue
		}
		source_id := source.id
		// vfmt off
		up_expr := {
			is_active == u8(0),
			updater_id == ctx.svc_iam.user_id,
			updated_at == now
		}
		// vfmt on
		sql db {
			dynamic update BaseTimeZoneSource set up_expr where id == source_id
		} or { return error('Failed to deactivate time zone source ${source.code}: ${err}') }
	}
}

fn record_time_zone_sync_failure_repo(mut ctx Context, source TimeZoneSourceConfig, message string) ! {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	now := time.now()
	source_code := source.code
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

	record := BaseTimeZoneSource{
		id:              if source.id == '' { rand.uuid_v7() } else { source.id }
		code:            source.code
		provider:        source.provider
		name:            source.name
		homepage:        source.homepage
		data_url:        source.data_url
		status:          0
		is_active:       if source.is_active { 1 } else { 0 }
		last_checked_at: now
		last_error:      message
		updater_id:      ctx.svc_iam.user_id
		updated_at:      now
		creator_id:      ctx.svc_iam.user_id
		created_at:      now
		del_flag:        0
	}
	sql db {
		insert record into BaseTimeZoneSource
	} or { return error('Failed to create time zone source error: ${err}') }
}
