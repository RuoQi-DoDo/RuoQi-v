module schema_iam

@[comment: '平台角色菜单权限关联']
@[unique_key: 'role_id,menu_id']
@[table: 'iam_platform_role_menu']
pub struct IamPlatformRoleMenu {
pub:
	role_id string @[comment: '平台角色ID→iam_platform_role.id'; sql_type: 'CHAR(36)']
	menu_id string @[comment: '菜单ID→pf_menu.id'; sql_type: 'CHAR(36)']
}
