module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_position { FindPositionAllReq, find_position_all_usecase }
import model.schema_team { TmPosition }

@[description: '查询平台团队岗位。']
@[veb.OpenApiSummary('查询平台团队岗位')]
@['/find_position_all'; post; veb.OpenApi('find_position_all_metadata')]
pub fn (app &PlatformTeam) find_position_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindPositionAllReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_position_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) find_position_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindPositionAllReq](query: false)!
	operation.response[[]TmPosition](envelope: 'data')!
}
