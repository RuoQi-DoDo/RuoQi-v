module schema_iam

import time

@[comment: '平台运营角色']
@[unique_key: 'code']
@[table: 'iam_platform_role']
pub struct IamPlatformRole {
pub:
	id          string     @[comment: 'UUID'; immutable; primary; sql_type: 'CHAR(36)']
	code        string     @[comment: '角色编码'; sql_type: 'VARCHAR(64)']
	name        string     @[comment: '角色名称'; sql_type: 'VARCHAR(255)']
	description string     @[comment: '角色说明'; sql_type: 'VARCHAR(500)']
	status      u8         @[comment: '0: 禁用/无效 1: 正常/有效'; default: 1; sql_type: 'smallint']
	updater_id  ?string    @[comment: '修改者ID'; sql_type: 'CHAR(36)']
	updated_at  time.Time  @[comment: '修改日期'; sql_type: 'TIMESTAMP']
	creator_id  ?string    @[comment: '创建者ID'; immutable; sql_type: 'CHAR(36)']
	created_at  time.Time  @[comment: '创建日期'; immutable; sql_type: 'TIMESTAMP']
	del_flag    i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; sql_type: 'smallint']
	deleted_at  ?time.Time @[comment: '删除日期'; sql_type: 'TIMESTAMP']
}
