module schema_team

// unique_key 说明：同一 team 下同一账号域的同一用户对同一角色只能有一条记录；
// 用户可持有多个角色（多行），防止同一角色重复分配。
@[comment: '团队成员角色关联表']
@[unique_key: 'team_id,principal_type,user_id,role_id']
@[table: 'tm_member_role']
pub struct TmMemberRole {
pub:
	team_id        string @[comment: '团队ID'; sql_type: 'CHAR(36)']
	principal_type string @[comment: '成员账号域：platform_operator/external_account'; default: 'external_account'; sql_type: 'VARCHAR(32)']
	user_id        string @[comment: '用户ID'; sql_type: 'CHAR(36)']
	role_id        string @[comment: '团队角色ID→tm_role.id'; sql_type: 'CHAR(36)']
}
