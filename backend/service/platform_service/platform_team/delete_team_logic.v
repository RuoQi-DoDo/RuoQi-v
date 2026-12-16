module platform_team

import dto
import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { delete_team_usecase }

@[description: '删除平台团队。']
@[veb.OpenApiSummary('删除平台团队')]
@['/delete_team'; post; veb.OpenApi('delete_team_metadata')]
pub fn (app &PlatformTeam) delete_team_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_team_usecase(mut ctx, req, 'platform') or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) delete_team_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}
