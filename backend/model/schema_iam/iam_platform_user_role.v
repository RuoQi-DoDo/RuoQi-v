module schema_iam

@[comment: '平台运营账号角色关联']
@[unique_key: 'user_id,role_id']
@[table: 'iam_platform_user_role']
pub struct IamPlatformUserRole {
pub:
	user_id string @[comment: '平台运营账号ID'; sql_type: 'CHAR(36)']
	role_id string @[comment: '平台角色ID→iam_platform_role.id'; sql_type: 'CHAR(36)']
}
