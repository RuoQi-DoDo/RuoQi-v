module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { RemoveMemberReq, remove_member_usecase }
import dto

@[description: '移除平台团队成员。']
@[veb.OpenApiSummary('移除平台团队成员')]
@['/remove_member'; post; veb.OpenApi('remove_member_metadata')]
pub fn (app &PlatformTeam) remove_member_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[RemoveMemberReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := remove_member_usecase(mut ctx, req, 'platform_operator') or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) remove_member_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[RemoveMemberReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}
