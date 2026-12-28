module schema_base

import time

/*
时区数据源渠道记录。

BaseTimeZone 保存 IANA tzdb 编译后的时区快照；本表保存数据源、版本和最近一次
在线同步结果，供「渠道 → 时区渠道」与「基础 → 时区数据库」共用。
*/

@[table: 'base_time_zone_source']
@[comment: '时区数据源渠道']
pub struct BaseTimeZoneSource {
pub:
	id              string     @[comment: 'UUID'; immutable; primary; sql: 'id'; sql_type: 'CHAR(36)']
	code            string     @[comment: '数据源编码'; sql_type: 'VARCHAR(64)']
	provider        string     @[comment: '同步适配器编码'; sql_type: 'VARCHAR(64)']
	name            string     @[comment: '数据源名称'; sql_type: 'VARCHAR(128)']
	homepage        string     @[comment: '数据源主页'; sql_type: 'VARCHAR(512)']
	data_url        string     @[comment: '在线更新地址'; sql_type: 'VARCHAR(512)']
	current_version string     @[comment: '当前已安装版本'; sql_type: 'VARCHAR(32)']
	latest_version  string     @[comment: '最近检查到的版本'; sql_type: 'VARCHAR(32)']
	timezone_count  int        @[comment: '时区数量'; sql_type: 'INT']
	status          u8         @[comment: '状态：0 异常，1 可用'; sql_type: 'SMALLINT']
	is_active       u8         @[comment: '是否当前时区数据库使用的渠道：0 否，1 是'; sql_type: 'SMALLINT']
	last_synced_at  ?time.Time @[comment: '最近同步时间'; sql_type: 'TIMESTAMP']
	last_checked_at ?time.Time @[comment: '最近检查时间'; sql_type: 'TIMESTAMP']
	last_error      string     @[comment: '最近一次同步错误'; sql_type: 'TEXT']
	updater_id      ?string    @[comment: '修改者ID'; omitempty; sql_type: 'CHAR(36)']
	updated_at      time.Time  @[comment: '修改时间'; omitempty; sql_type: 'TIMESTAMP']
	creator_id      ?string    @[comment: '创建者ID'; immutable; omitempty; sql_type: 'CHAR(36)']
	created_at      time.Time  @[comment: '创建时间'; immutable; omitempty; sql_type: 'TIMESTAMP']
	del_flag        i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; omitempty; sql_type: 'SMALLINT']
	deleted_at      ?time.Time @[comment: '删除时间'; omitempty; sql_type: 'TIMESTAMP']
}
