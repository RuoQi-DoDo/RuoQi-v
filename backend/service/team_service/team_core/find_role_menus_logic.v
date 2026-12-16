module team_core

import veb
import log
import json2 as json
import model { Context }
import model.schema_team { TmRoleMenu }
import common.api

// ═══ Handler ═══
@[description: '查询角色已分配的菜单。']
@[veb.OpenApiSummary('查询角色已分配的菜单')]
@['/find_role_menus'; post; veb.OpenApi('find_role_menus_metadata')]
pub fn (app &TeamCore) find_role_menus_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindRolePermReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_role_menus_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) find_role_menus_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindRolePermReq](query: false)!
	operation.response[[]TmRoleMenu](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_role_menus_usecase(mut ctx Context, req FindRolePermReq) ![]TmRoleMenu {
	find_role_menus_domain(&req)!
	return find_role_menus_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_role_menus_domain(req &FindRolePermReq) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
	if req.role_id == '' {
		return error('role_id is required')
	}
}

// ═══ Repository ═══
fn find_role_menus_repo(mut ctx Context, req FindRolePermReq) ![]TmRoleMenu {
	ctx.scope_sc.team_id = req.team_id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	result := sql db {
		select from TmRoleMenu where team_id == req.team_id && role_id == req.role_id
	} or { return error('Failed: ${err}') }
	return result
}
