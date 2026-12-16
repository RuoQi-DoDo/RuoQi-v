module team_core

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_team { TmRoleMenu }
import common.api

// ═══ Handler ═══
@[description: '为角色分配菜单。']
@[veb.OpenApiSummary('为角色分配菜单')]
@['/assign_role_menu'; post; veb.OpenApi('assign_role_menu_metadata')]
pub fn (app &TeamCore) assign_role_menu_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AssignRoleMenuReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := assign_role_menu_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) assign_role_menu_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AssignRoleMenuReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn assign_role_menu_usecase(mut ctx Context, req AssignRoleMenuReq) !dto.MsgResp {
	assign_role_menu_domain(&req)!
	return assign_role_menu_repo(mut ctx, req)
}

// ═══ Domain ═══
fn assign_role_menu_domain(req &AssignRoleMenuReq) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
	if req.role_id == '' {
		return error('role_id is required')
	}
}

// ═══ DTO ═══
pub struct AssignRoleMenuReq {
	team_id  string   @[json: 'teamId'; description: '团队 ID']
	role_id  string   @[json: 'roleId'; description: '角色 ID']
	menu_ids []string @[json: 'menuIds'; description: '菜单 ID 列表']
}

// ═══ Repository ═══
fn assign_role_menu_repo(mut ctx Context, req AssignRoleMenuReq) !dto.MsgResp {
	ctx.scope_sc.team_id = req.team_id
	mut db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	db.execute('BEGIN') or { return error('Failed to begin transaction: ${err}') }

	sql db {
		delete from TmRoleMenu where team_id == req.team_id && role_id == req.role_id
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to delete existing role menu assignments: ${err}')
	}

	for menu_id in req.menu_ids {
		rm := TmRoleMenu{
			team_id: req.team_id
			role_id: req.role_id
			menu_id: menu_id
		}
		sql db {
			insert rm into TmRoleMenu
		} or {
			db.execute('ROLLBACK') or {}
			return error('Failed to insert role menu assignment: ${err}')
		}
	}

	db.execute('COMMIT') or { return error('Failed to commit transaction: ${err}') }

	return dto.MsgResp{
		msg: 'Role Menu assigned'
	}
}
