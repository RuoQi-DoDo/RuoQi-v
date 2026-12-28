module timezone

import model.schema_base { BaseTimeZoneSource }
import time

const iana_provider_code = 'iana'

/// 时区渠道配置。渠道编码用于数据库标识，provider 用于选择同步适配器。
pub struct TimeZoneSourceConfig {
pub:
	id        string
	code      string
	provider  string
	name      string
	homepage  string
	data_url  string
	is_active bool
}

/// 任意时区渠道同步后得到的统一快照。
pub struct TimeZoneSnapshot {
	version    string
	fetched_at time.Time
	zones      []SyncZoneSnapshot
}

fn builtin_time_zone_sources() []TimeZoneSourceConfig {
	return [
		TimeZoneSourceConfig{
			id:        iana_source_id
			code:      iana_source_code
			provider:  iana_provider_code
			name:      iana_source_name
			homepage:  iana_homepage
			data_url:  iana_data_url_from_env()
			is_active: true
		},
	]
}

fn default_time_zone_source_config() TimeZoneSourceConfig {
	return builtin_time_zone_sources()[0]
}

fn builtin_time_zone_source_by_code(code string) ?TimeZoneSourceConfig {
	for source in builtin_time_zone_sources() {
		if source.code == code {
			return source
		}
	}
	return none
}

fn time_zone_source_config_from_row(row BaseTimeZoneSource) TimeZoneSourceConfig {
	return TimeZoneSourceConfig{
		id:        row.id
		code:      row.code
		provider:  if row.provider == '' { iana_provider_code } else { row.provider }
		name:      row.name
		homepage:  row.homepage
		data_url:  row.data_url
		is_active: row.is_active != 0
	}
}

/// 时区渠道同步适配器入口。
///
/// 新渠道接入时在此注册 provider，并实现独立的同步函数；同步流程、
/// 数据源状态持久化和数据库替换逻辑均不需要修改。
fn sync_time_zone_provider(source TimeZoneSourceConfig) !TimeZoneSnapshot {
	return match source.provider {
		iana_provider_code { sync_iana_tzdb_source(source) }
		else { error('不支持的时区渠道适配器：${source.provider}') }
	}
}

fn sync_iana_tzdb_source(source TimeZoneSourceConfig) !TimeZoneSnapshot {
	compressed := download_iana_archive(source.data_url)!
	return parse_iana_snapshot_from_bytes(compressed, time.now())
}
