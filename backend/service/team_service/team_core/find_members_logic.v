module team_core

import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_team { TmMember, TmMemberRole }
import common.api

// ═══ Handler ═══
@[description: '查询团队成员。']
@[veb.OpenApiSummary('查询团队成员')]
@['/find_members'; post; veb.OpenApi('find_members_metadata')]
pub fn (app &TeamCore) find_members_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindMembersReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_members_usecase(mut ctx, req, 'external_account') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) find_members_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindMembersReq](query: false)!
	operation.response[FindMembersResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_members_usecase(mut ctx Context, req FindMembersReq, principal_type string) !FindMembersResp {
	find_members_domain(&req)!
	return find_members_repo(mut ctx, req, principal_type)
}

// ═══ Domain ═══
fn find_members_domain(req &FindMembersReq) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
}

// ═══ DTO ═══
pub struct FindMembersReq {
	team_id string @[json: 'teamId'; description: '团队 ID']
}

pub struct MemberInfo {
	user_id        string    @[json: 'userId']
	principal_type string    @[json: 'principalType']
	joined_at      time.Time @[json: 'joinedAt']
	status         u8        @[json: 'status']
	role_ids       []string  @[json: 'roleIds']
}

pub struct FindMembersResp {
	members []MemberInfo @[json: 'members'; description: '成员列表']
}

// ═══ Repository ═══
fn find_members_repo(mut ctx Context, req FindMembersReq, principal_type string) !FindMembersResp {
	ctx.scope_sc.team_id = req.team_id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn') } }

	// 1. 查询所有成员实体
	members := sql db {
			select from TmMember where team_id == req.team_id && principal_type == principal_type
			&& del_flag == 0
	} or { return error('Failed to query members: ${err}') }

	// 2. 查询所有角色分配
	all_roles := sql db {
			select from TmMemberRole where team_id == req.team_id && principal_type == principal_type
	} or { return error('Failed to query member roles: ${err}') }

	// 3. 构建 user_id → role_ids 映射（O(n+m)）
	mut role_map := map[string][]string{}
	for mr in all_roles {
		role_map[mr.user_id] << mr.role_id
	}

	// 4. 组装：成员 + 角色列表
	mut result := []MemberInfo{cap: members.len}
	for m in members {
		result << MemberInfo{
			user_id:        m.user_id
			principal_type: m.principal_type
			joined_at:      m.joined_at
			status:         m.status
			role_ids:       role_map[m.user_id]
		}
	}

	return FindMembersResp{
		members: result
	}
}
