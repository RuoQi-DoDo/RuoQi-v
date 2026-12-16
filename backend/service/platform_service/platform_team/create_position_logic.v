module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_position { CreatePositionReq, create_position_usecase }
import dto

@[description: '创建平台团队岗位。']
@[veb.OpenApiSummary('创建平台团队岗位')]
@['/create_position'; post; veb.OpenApi('create_position_metadata')]
pub fn (app &PlatformTeam) create_position_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreatePositionReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_position_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) create_position_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreatePositionReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}
