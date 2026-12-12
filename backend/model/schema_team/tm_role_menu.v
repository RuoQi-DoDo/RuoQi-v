module schema_team

@[comment: '团队角色菜单关联表']
@[unique_key: 'team_id,role_id,menu_id']
@[table: 'tm_role_menu']
pub struct TmRoleMenu {
pub:
	team_id string @[comment: '团队ID'; sql_type: 'CHAR(36)']
	role_id string @[comment: '团队角色ID→tm_role.id'; sql_type: 'CHAR(36)']
	menu_id string @[comment: '菜单ID'; sql_type: 'CHAR(36)']
}
