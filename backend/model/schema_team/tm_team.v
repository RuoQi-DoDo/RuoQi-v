module schema_team

import time

// owner_type 区分团队归属：
//   platform — 平台团队，tenant_id 为空
//   tenant   — 租户团队，tenant_id 必须指向 tn_tenant.id
@[comment: '团队表（平台团队/租户团队）']
@[table: 'tm_team']
pub struct TmTeam {
pub:
	id          string     @[comment: 'UUID'; immutable; primary; sql_type: 'CHAR(36)']
	owner_type  string     @[comment: '团队所有者类型：platform/tenant'; sql_type: 'VARCHAR(32)']
	tenant_id   ?string    @[comment: '所属租户ID；平台团队为空'; index: 'idx_tm_team_tenant'; sql_type: 'CHAR(36)']
	name        string     @[comment: '团队名称'; sql_type: 'VARCHAR(255)']
	description string     @[comment: '描述'; sql_type: 'VARCHAR(255)']
	status      u8         @[comment: '0: 禁用/无效 1: 正常/有效'; default: 1; sql_type: 'smallint']
	updater_id  string     @[comment: '修改者ID'; sql_type: 'CHAR(36)']
	updated_at  time.Time  @[comment: '修改日期'; sql_type: 'TIMESTAMP']
	creator_id  string     @[comment: '创建者ID'; immutable; sql_type: 'CHAR(36)']
	created_at  time.Time  @[comment: '创建日期'; immutable; sql_type: 'TIMESTAMP']
	del_flag    i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; sql_type: 'smallint']
	deleted_at  ?time.Time @[comment: '删除日期'; sql_type: 'TIMESTAMP']
}
