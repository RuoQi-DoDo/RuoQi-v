module schema_team

import time

// principal_type 区分平台运营账号和外部账号：
//   platform_operator — 平台团队成员
//   external_account  — 租户团队成员
@[unique_key: 'team_id,principal_type,user_id']
@[comment: '团队成员表']
@[table: 'tm_member']
pub struct TmMember {
pub:
	team_id        string     @[comment: '团队ID'; sql_type: 'CHAR(36)']
	principal_type string     @[comment: '成员账号域：platform_operator/external_account'; default: 'external_account'; sql_type: 'VARCHAR(32)']
	user_id        string     @[comment: '用户ID'; sql_type: 'CHAR(36)']
	joined_at      time.Time  @[comment: '加入日期'; sql_type: 'TIMESTAMP']
	status         u8         @[comment: '0: 停用/无效 1: 正常/有效'; default: 1; sql_type: 'smallint']
	updater_id     ?string    @[comment: '修改者ID'; sql_type: 'CHAR(36)']
	updated_at     time.Time  @[comment: '修改日期'; sql_type: 'TIMESTAMP']
	creator_id     ?string    @[comment: '创建者ID'; immutable; sql_type: 'CHAR(36)']
	created_at     time.Time  @[comment: '创建日期'; immutable; sql_type: 'TIMESTAMP']
	del_flag       i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; sql_type: 'smallint']
	deleted_at     ?time.Time @[comment: '删除日期'; sql_type: 'TIMESTAMP']
}
