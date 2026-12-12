module schema_team

@[comment: '团队角色API关联表']
@[unique_key: 'team_id,role_id,api_id']
@[table: 'tm_role_api']
pub struct TmRoleApi {
pub:
	team_id string @[comment: '团队ID'; sql_type: 'CHAR(36)']
	role_id string @[comment: '团队角色ID→tm_role.id'; sql_type: 'CHAR(36)']
	api_id  string @[comment: 'API ID'; sql_type: 'CHAR(36)']
}
