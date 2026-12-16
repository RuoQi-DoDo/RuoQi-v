module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { CreateTmReq, create_team_usecase }
import dto

@[description: '创建平台团队。']
@[veb.OpenApiSummary('创建平台团队')]
@['/create_team'; post; veb.OpenApi('create_team_metadata')]
pub fn (app &PlatformTeam) create_team_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateTmReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_team_usecase(mut ctx, req, 'platform') or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) create_team_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateTmReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}
