module team_position

import veb
import log
import json2 as json
import model { Context }
import model.schema_team { TmPosition }
import common.api

// ═══ Handler ═══
@[description: '查询岗位列表。']
@[veb.OpenApiSummary('查询岗位列表')]
@['/find_position_all'; post; veb.OpenApi('find_position_all_metadata')]
pub fn (app &TeamPosition) find_position_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindPositionAllReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_position_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamPosition) find_position_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindPositionAllReq](query: false)!
	operation.response[[]TmPosition](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_position_all_usecase(mut ctx Context, req FindPositionAllReq) ![]TmPosition {
	return find_position_all_repo(mut ctx, req)
}

// ═══ DTO ═══
pub struct FindPositionAllReq {
	team_id string @[json: 'teamId'; description: '团队 ID']
}

// ═══ Repository ═══
fn find_position_all_repo(mut ctx Context, req FindPositionAllReq) ![]TmPosition {
	ctx.scope_sc.team_id = req.team_id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	return sql db {
		select from TmPosition where team_id == req.team_id && del_flag == 0 order by sort
	} or { return error('Failed: ${err}') }
}
