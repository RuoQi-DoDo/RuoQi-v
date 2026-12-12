module schema_iam

@[comment: '平台角色API权限关联']
@[unique_key: 'role_id,api_id']
@[table: 'iam_platform_role_api']
pub struct IamPlatformRoleApi {
pub:
	role_id string @[comment: '平台角色ID→iam_platform_role.id'; sql_type: 'CHAR(36)']
	api_id  string @[comment: 'API ID→pf_api.id'; sql_type: 'CHAR(36)']
}
