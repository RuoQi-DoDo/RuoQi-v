module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_position { UpdatePositionReq, update_position_usecase }
import dto

@[description: '更新平台团队岗位。']
@[veb.OpenApiSummary('更新平台团队岗位')]
@['/update_position'; post; veb.OpenApi('update_position_metadata')]
pub fn (app &PlatformTeam) update_position_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[UpdatePositionReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := update_position_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) update_position_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdatePositionReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}
