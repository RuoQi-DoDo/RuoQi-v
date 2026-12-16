module team_position

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_team { TmPosition }
import common.api

// ═══ Handler ═══
@[description: '删除团队岗位。']
@[veb.OpenApiSummary('删除团队岗位')]
@['/delete_position'; post; veb.OpenApi('delete_position_metadata')]
pub fn (app &TeamPosition) delete_position_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_position_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamPosition) delete_position_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_position_usecase(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	delete_position_domain(&req)!
	return delete_position_repo(mut ctx, req)
}

// ═══ Domain ═══
fn delete_position_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn delete_position_repo(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update TmPosition set del_flag = -1, updated_at = time.now() where id == req.id
		&& del_flag == 0
	} or { return error('Failed to delete position: ${err}') }
	return dto.MsgResp{
		msg: 'Position deleted'
	}
}
