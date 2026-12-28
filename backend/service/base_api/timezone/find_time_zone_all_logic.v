module timezone

import common.api
import log
import model { Context }
import model.schema_base { BaseTimeZone, BaseTimeZoneSource }
import time
import veb

// ═══ Handler ═══
@[description: '查询当前时区渠道、时区快照、UTC 偏移和夏令时状态。']
@[veb.OpenApiSummary('查询时区数据库')]
@['/all'; get; veb.OpenApi('find_time_zone_all_metadata')]
pub fn (app &TimeZone) find_time_zone_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	result := find_time_zone_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TimeZone) find_time_zone_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[TimeZoneListResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_time_zone_all_usecase(mut ctx Context) !TimeZoneListResp {
	find_time_zone_all_domain()
	return find_time_zone_all_repo(mut ctx)
}

// ═══ Domain ═══
fn find_time_zone_all_domain() {
}

// ═══ DTO ═══
pub struct TimeZoneSourceData {
	code            string @[json: 'code'; description: '数据源编码']
	provider        string @[json: 'provider'; description: '同步适配器编码']
	name            string @[json: 'name'; description: '数据源名称']
	homepage        string @[json: 'homepage'; description: '数据源主页']
	data_url        string @[json: 'dataUrl'; description: '在线更新地址']
	current_version string @[json: 'currentVersion'; description: '当前版本']
	latest_version  string @[json: 'latestVersion'; description: '最近检查到的版本']
	timezone_count  int    @[json: 'timezoneCount'; description: '时区数量']
	status          u8     @[json: 'status'; description: '状态：0 异常，1 可用']
	is_active       bool   @[json: 'isActive'; description: '是否当前时区数据库使用的渠道']
	last_synced_at  string @[json: 'lastSyncedAt'; description: '最近同步时间']
	last_checked_at string @[json: 'lastCheckedAt'; description: '最近检查时间']
	last_error      string @[json: 'lastError'; description: '最近一次同步错误']
}

pub struct TimeZoneData {
	id                 string @[json: 'id'; description: '唯一标识']
	sort               ?int   @[json: 'sort'; description: '排序值']
	zone_id            string @[json: 'zoneId'; description: '时区 ID']
	utc_offset_seconds int    @[json: 'utcOffsetSeconds'; description: '当前 UTC 偏移秒数']
	utc_offset         string @[json: 'utcOffset'; description: '格式化 UTC 偏移']
	is_dst             bool   @[json: 'isDst'; description: '当前是否处于夏令时']
	dst                string @[json: 'dst'; description: '夏令时说明']
	city               string @[json: 'city'; description: '代表性地点']
}

pub struct TimeZoneListResp {
	source TimeZoneSourceData @[description: '数据源状态']
	total  int                @[description: '总记录数']
	data   []TimeZoneData     @[description: '响应数据']
}

// ═══ Repository ═══
fn find_time_zone_all_repo(mut ctx Context) !TimeZoneListResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	rows := sql db {
		select from BaseTimeZone order by sort
	} or { return error('Failed to query time zones: ${err}') }

	source_rows := sql db {
		select from BaseTimeZoneSource where is_active == 1 && del_flag == 0 limit 1
	} or { return error('Failed to query time zone source: ${err}') }

	source := if source_rows.len > 0 {
		time_zone_source_from_row(source_rows[0])
	} else {
		default_time_zone_source()
	}

	mut data := []TimeZoneData{cap: rows.len}
	for row in rows {
		is_dst := row.summer_start != 0
		offset_seconds := row.utc_offset
		dst_label := if is_dst {
			'夏令时（${format_utc_offset(offset_seconds)}）'
		} else {
			'无'
		}
		data << TimeZoneData{
			id:                 row.id
			sort:               row.sort
			zone_id:            row.time_zone_city
			utc_offset_seconds: offset_seconds
			utc_offset:         format_utc_offset(offset_seconds)
			is_dst:             is_dst
			dst:                dst_label
			city:               city_from_zone_id(row.time_zone_city)
		}
	}
	return TimeZoneListResp{
		source: source
		total:  data.len
		data:   data
	}
}

fn default_time_zone_source() TimeZoneSourceData {
	config := default_time_zone_source_config()
	return TimeZoneSourceData{
		code:            config.code
		provider:        config.provider
		name:            config.name
		homepage:        config.homepage
		data_url:        config.data_url
		status:          1
		is_active:       true
		last_synced_at:  ''
		last_checked_at: ''
	}
}

fn time_zone_source_from_row(row BaseTimeZoneSource) TimeZoneSourceData {
	return TimeZoneSourceData{
		code:            row.code
		provider:        row.provider
		name:            row.name
		homepage:        row.homepage
		data_url:        row.data_url
		current_version: row.current_version
		latest_version:  row.latest_version
		timezone_count:  row.timezone_count
		status:          row.status
		is_active:       row.is_active != 0
		last_synced_at:  format_optional_time(row.last_synced_at)
		last_checked_at: format_optional_time(row.last_checked_at)
		last_error:      row.last_error
	}
}

fn format_optional_time(value ?time.Time) string {
	if optional := value {
		if !optional.is_zero() {
			return optional.format_ss()
		}
	}
	return ''
}

fn format_utc_offset(offset_seconds int) string {
	sign := if offset_seconds < 0 { '-' } else { '+' }
	absolute := if offset_seconds < 0 { -offset_seconds } else { offset_seconds }
	hours := absolute / seconds_per_hour
	minutes := (absolute % seconds_per_hour) / seconds_per_minute
	return 'UTC${sign}${two_digits(hours)}:${two_digits(minutes)}'
}

fn two_digits(value int) string {
	if value < 10 {
		return '0${value}'
	}
	return '${value}'
}

fn city_from_zone_id(zone_id string) string {
	if zone_id == 'UTC' {
		return 'UTC'
	}
	parts := zone_id.split('/')
	return parts[parts.len - 1].replace('_', ' ')
}
