module middle

import model { Context }
import model.schema_iam {
	IamPlatformRole,
	IamPlatformRoleApi,
	IamPlatformUserRole,
	IamToken,
	IamUser,
}
import model.schema_team { TmMemberRole, TmRole, TmRoleApi }
import model.schema_platform { PfApi }
import common.auth.realm as auth_realm
import log

// get_userapilist_from_token 根据 token 获取用户 API 权限列表（Sys 认证用）。
// 新体系下由 datascope 接管数据隔离，此处保留最小实现以兼容现有中间件。
pub fn get_userapilist_from_token(mut ctx Context, req_token string) ![]string {
	log.debug('\${@METHOD}  \${@MOD}.\${@FILE_LINE}')

	db, conn := ctx.dbpool.acquire() or { return error('Failed to acquire DB conn: \${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: \${err}') }
	}

	// 从 IAM Token 表查找用户
	tokens := sql db {
		select from IamToken where token == req_token limit 1
	}!
	if tokens.len != 1 {
		return error('Token not found')
	}

	user_id := tokens[0].user_id

	// 查询用户在团队中的角色（tm_member_role）
	roles := sql db {
		select from TmMemberRole where user_id == user_id && principal_type == 'external_account'
	}!
	role_ids := roles.map(it.role_id)
	ctx.scope_sc.svc_sys_role_ids = role_ids

	// 返回角色 ID 列表作为权限码
	return role_ids
}

// find_user_apis_by_token 根据 token 查询用户可访问的 API 权限列表（JWT / Core 路径）
// 查询链: IamToken → TmMemberRole → TmRoleApi → PfApi
pub fn find_user_apis_by_token(mut ctx Context, req_token string) ![]string {
	log.debug('\${@METHOD}  \${@MOD}.\${@FILE_LINE}')

	db, conn := ctx.dbpool.acquire() or { return error('Failed to acquire DB conn: \${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: \${err}') } }

	tokens := sql db {
		select from IamToken where token == req_token limit 1
	}!
	if tokens.len != 1 {
		return error('Token not found')
	}
	user_id := tokens[0].user_id
	users := sql db {
		select from IamUser where id == user_id && del_flag == 0 limit 1
	} or { return error('Failed to query account realm: \${err}') }
	if users.len != 1 {
		return error('Account not found')
	}
	realm := auth_realm.normalize(users[0].realm)
	if !auth_realm.is_valid(realm) {
		return error('Account realm is invalid')
	}

	if auth_realm.is_platform(realm) {
		user_roles := sql db {
			select from IamPlatformUserRole where user_id == user_id
		} or { return error('Failed to query platform roles: \${err}') }
		role_ids := user_roles.map(it.role_id)
		if role_ids.len == 0 {
			return []string{}
		}
		roles := sql db {
			select from IamPlatformRole where id in role_ids && status == 1 && del_flag == 0
		} or { return []string{} }
		if roles.any(it.code == 'platform_super_admin') {
			return ['all']
		}
		role_apis := sql db {
			select from IamPlatformRoleApi where role_id in role_ids
		} or { return error('Failed to query platform role APIs: \${err}') }
		api_ids := role_apis.map(it.api_id)
		if api_ids.len == 0 {
			return []string{}
		}
		apis := sql db {
			select from PfApi where id in api_ids && del_flag == 0
		} or { return []string{} }
		return apis.map('\${it.method}:\${it.path}')
	}

	user_roles := sql db {
		select from TmMemberRole where user_id == user_id && principal_type == 'external_account'
	}!
	role_ids := user_roles.map(it.role_id)
	if role_ids.len == 0 {
		return []string{}
	}
	admin_roles := sql db {
		select from TmRole where id in role_ids && code == 'team_admin' && status == 1
		&& del_flag == 0
	} or { return []string{} }
	if admin_roles.len > 0 {
		return ['/business/tenants/teams']
	}
	role_apis := sql db {
		select from TmRoleApi where role_id in role_ids
	} or { return error('Failed to query role APIs: \${err}') }
	api_ids := role_apis.map(it.api_id)
	if api_ids.len == 0 {
		return []string{}
	}
	apis := sql db {
		select from PfApi where id in api_ids && del_flag == 0
	} or { return []string{} }

	return apis.map('\${it.method}:\${it.path}')
}

// find_team_apis_by_token 只查询当前 Team 内外部账号角色的 API scope。
// 不能复用用户所有团队的角色，否则 A 团队的 scope 会被带到 B 团队。
pub fn find_team_apis_by_token(mut ctx Context, req_token string, team_id string) ![]string {
	log.debug('\${@METHOD}  \${@MOD}.\${@FILE_LINE}')
	if team_id == '' {
		return []string{}
	}

	db, conn := ctx.dbpool.acquire() or { return error('Failed to acquire DB conn: \${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: \${err}') } }

	tokens := sql db {
		select from IamToken where token == req_token limit 1
	}!
	if tokens.len != 1 {
		return error('Token not found')
	}
	user_id := tokens[0].user_id

	member_roles := sql db {
		select from TmMemberRole where team_id == team_id && user_id == user_id
		&& principal_type == 'external_account'
	} or { return error('Failed to query team member roles: \${err}') }
	role_ids := member_roles.map(it.role_id)
	if role_ids.len == 0 {
		return []string{}
	}

	admin_roles := sql db {
		select from TmRole where id in role_ids && team_id == team_id
		&& code == 'team_admin' && status == 1 && del_flag == 0
	} or { return []string{} }
	if admin_roles.len > 0 {
		return ['/business/tenants/teams']
	}

	role_apis := sql db {
		select from TmRoleApi where team_id == team_id && role_id in role_ids
	} or { return error('Failed to query team role APIs: \${err}') }
	api_ids := role_apis.map(it.api_id)
	if api_ids.len == 0 {
		return []string{}
	}
	apis := sql db {
		select from PfApi where id in api_ids && del_flag == 0
	} or { return []string{} }
	return apis.map('\${it.method}:\${it.path}')
}
