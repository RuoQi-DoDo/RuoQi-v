module team_core

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_team { TmTeam }
import common.api

// ═══ Handler ═══
@[description: '删除团队。']
@[veb.OpenApiSummary('删除团队')]
@['/delete_team'; post; veb.OpenApi('delete_team_metadata')]
pub fn (app &TeamCore) delete_team_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_team_usecase(mut ctx, req, 'tenant') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) delete_team_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_team_usecase(mut ctx Context, req dto.IdReq, owner_type string) !dto.MsgResp {
	delete_team_domain(&req)!
	return delete_team_repo(mut ctx, req, owner_type)
}

// ═══ Domain ═══
fn delete_team_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn delete_team_repo(mut ctx Context, req dto.IdReq, owner_type string) !dto.MsgResp {
	ctx.scope_sc.team_id = req.id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update TmTeam set del_flag = -1, updated_at = time.now() where id == req.id
		&& owner_type == owner_type && del_flag == 0
	} or { return error('Failed to delete team: ${err}') }
	return dto.MsgResp{
		msg: 'Team deleted'
	}
}
