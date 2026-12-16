module team_core

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_team { TmRoleApi }
import common.api

// ═══ Handler ═══
@[description: '为角色分配 API。']
@[veb.OpenApiSummary('为角色分配 API')]
@['/assign_role_api'; post; veb.OpenApi('assign_role_api_metadata')]
pub fn (app &TeamCore) assign_role_api_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AssignRoleApiReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := assign_role_api_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) assign_role_api_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AssignRoleApiReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn assign_role_api_usecase(mut ctx Context, req AssignRoleApiReq) !dto.MsgResp {
	assign_role_api_domain(&req)!
	return assign_role_api_repo(mut ctx, req)
}

// ═══ Domain ═══
fn assign_role_api_domain(req &AssignRoleApiReq) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
	if req.role_id == '' {
		return error('role_id is required')
	}
}

// ═══ DTO ═══
pub struct AssignRoleApiReq {
	team_id string   @[json: 'teamId'; description: '团队 ID']
	role_id string   @[json: 'roleId'; description: '角色 ID']
	api_ids []string @[json: 'apiIds'; description: 'API ID 列表']
}

// ═══ Repository ═══
fn assign_role_api_repo(mut ctx Context, req AssignRoleApiReq) !dto.MsgResp {
	ctx.scope_sc.team_id = req.team_id
	mut db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	db.execute('BEGIN') or { return error('Failed to begin transaction: ${err}') }

	sql db {
		delete from TmRoleApi where team_id == req.team_id && role_id == req.role_id
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to delete existing role API assignments: ${err}')
	}

	for api_id in req.api_ids {
		ra := TmRoleApi{
			team_id: req.team_id
			role_id: req.role_id
			api_id:  api_id
		}
		sql db {
			insert ra into TmRoleApi
		} or {
			db.execute('ROLLBACK') or {}
			return error('Failed to insert role API assignment: ${err}')
		}
	}

	db.execute('COMMIT') or { return error('Failed to commit transaction: ${err}') }

	return dto.MsgResp{
		msg: 'Role API assigned'
	}
}
