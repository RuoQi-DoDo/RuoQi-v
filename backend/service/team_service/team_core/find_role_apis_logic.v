module team_core

import veb
import log
import json2 as json
import model { Context }
import model.schema_team { TmRoleApi }
import common.api

// ═══ Handler ═══
@[description: '查询角色已分配的 API。']
@[veb.OpenApiSummary('查询角色已分配的 API')]
@['/find_role_apis'; post; veb.OpenApi('find_role_apis_metadata')]
pub fn (app &TeamCore) find_role_apis_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindRolePermReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_role_apis_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) find_role_apis_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindRolePermReq](query: false)!
	operation.response[[]TmRoleApi](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_role_apis_usecase(mut ctx Context, req FindRolePermReq) ![]TmRoleApi {
	find_role_apis_domain(&req)!
	return find_role_apis_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_role_apis_domain(req &FindRolePermReq) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
	if req.role_id == '' {
		return error('role_id is required')
	}
}

// ═══ DTO ═══
pub struct FindRolePermReq {
	team_id string @[json: 'teamId'; description: '团队 ID']
	role_id string @[json: 'roleId'; description: '角色 ID']
}

// ═══ Repository ═══
fn find_role_apis_repo(mut ctx Context, req FindRolePermReq) ![]TmRoleApi {
	ctx.scope_sc.team_id = req.team_id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	result := sql db {
		select from TmRoleApi where team_id == req.team_id && role_id == req.role_id
	} or { return error('Failed: ${err}') }
	return result
}
