module tenant_portal

import veb
import log
import time
import model { Context }
import model.schema_team { TmMember, TmMemberRole, TmRole, TmTeam }
import model.schema_tenant { TnTenant }
import common.api

// ═══ Handler ═══
@[description: '查询当前外部账号的商户和团队上下文。']
@[veb.OpenApiSummary('查询当前外部账号的商户和团队上下文')]
@['/contexts'; get; veb.OpenApi('find_contexts_metadata')]
pub fn (app &TenantPortal) find_contexts_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_contexts_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TenantPortal) find_contexts_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[TenantContextsResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_contexts_usecase(mut ctx Context) !TenantContextsResp {
	return find_contexts_repo(mut ctx)
}

// ═══ DTO ═══
pub struct OwnedTenantContext {
	tenant_id string @[json: 'tenantId']
	name      string @[json: 'name']
	type      u8     @[json: 'type']
	status    u8     @[json: 'status']
}

pub struct JoinedTeamContext {
	team_id     string    @[json: 'teamId']
	team_name   string    @[json: 'teamName']
	tenant_id   string    @[json: 'tenantId']
	tenant_name string    @[json: 'tenantName']
	joined_at   time.Time @[json: 'joinedAt']
	role_ids    []string  @[json: 'roleIds']
	role_names  []string  @[json: 'roleNames']
}

pub struct TenantContextsResp {
	owned_tenants []OwnedTenantContext @[json: 'ownedTenants']
	joined_teams  []JoinedTeamContext  @[json: 'joinedTeams']
}

// ═══ Repository ═══
fn find_contexts_repo(mut ctx Context) !TenantContextsResp {
	db, conn := ctx.dbpool.acquire() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	mut named_role_rows := []TmRole{}

	owned_rows := sql db {
		select from TnTenant where owner_id == ctx.svc_iam.user_id && status == 1 && del_flag == 0
		order by created_at desc
	} or { return error('Failed to query owned tenants: ${err}') }
	mut owned_tenants := []OwnedTenantContext{cap: owned_rows.len}
	for tenant in owned_rows {
		owned_tenants << OwnedTenantContext{
			tenant_id: tenant.id
			name:      tenant.name
			type:      tenant.type
			status:    tenant.status
		}
	}

	member_rows := sql db {
		select from TmMember where user_id == ctx.svc_iam.user_id
		&& principal_type == 'external_account' && status == 1 && del_flag == 0
	} or { return error('Failed to query team memberships: ${err}') }
	if member_rows.len == 0 {
		return TenantContextsResp{
			owned_tenants: owned_tenants
		}
	}

	mut joined_at_by_team := map[string]time.Time{}
	mut team_ids := []string{cap: member_rows.len}
	for member in member_rows {
		joined_at_by_team[member.team_id] = member.joined_at
		team_ids << member.team_id
	}

	team_rows := sql db {
		select from TmTeam where id in team_ids && owner_type == 'tenant' && del_flag == 0
	} or { return error('Failed to query joined teams: ${err}') }
	if team_rows.len == 0 {
		return TenantContextsResp{
			owned_tenants: owned_tenants
		}
	}

	mut tenant_ids := []string{}
	mut seen_tenant := map[string]bool{}
	for team in team_rows {
		tenant_id := team.tenant_id or { '' }
		if tenant_id != '' && !seen_tenant[tenant_id] {
			seen_tenant[tenant_id] = true
			tenant_ids << tenant_id
		}
	}
	tenant_rows := sql db {
		select from TnTenant where id in tenant_ids && del_flag == 0
	} or { return error('Failed to query team tenants: ${err}') }
	mut tenant_name_by_id := map[string]string{}
	for tenant in tenant_rows {
		tenant_name_by_id[tenant.id] = tenant.name
	}

	member_role_rows := sql db {
		select from TmMemberRole where user_id == ctx.svc_iam.user_id
		&& principal_type == 'external_account'
	} or { return error('Failed to query team roles: ${err}') }
	mut role_ids_by_team := map[string][]string{}
	mut all_role_ids := []string{}
	mut seen_role := map[string]bool{}
	for member_role in member_role_rows {
		role_ids_by_team[member_role.team_id] << member_role.role_id
		if !seen_role[member_role.role_id] {
			seen_role[member_role.role_id] = true
			all_role_ids << member_role.role_id
		}
	}
	mut role_name_by_id := map[string]string{}
	if all_role_ids.len > 0 {
		named_role_rows = sql db {
			select from TmRole where id in all_role_ids && del_flag == 0
		} or { return error('Failed to query role names: ${err}') }
		for role in named_role_rows {
			role_name_by_id[role.id] = role.name
		}
	}

	mut joined_teams := []JoinedTeamContext{cap: team_rows.len}
	for team in team_rows {
		tenant_id := team.tenant_id or { '' }
		role_ids := role_ids_by_team[team.id]
		mut role_names := []string{cap: role_ids.len}
		for role_id in role_ids {
			role_names << role_name_by_id[role_id]
		}
		joined_teams << JoinedTeamContext{
			team_id:     team.id
			team_name:   team.name
			tenant_id:   tenant_id
			tenant_name: tenant_name_by_id[tenant_id]
			joined_at:   joined_at_by_team[team.id]
			role_ids:    role_ids
			role_names:  role_names
		}
	}

	return TenantContextsResp{
		owned_tenants: owned_tenants
		joined_teams:  joined_teams
	}
}
