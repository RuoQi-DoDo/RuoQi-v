module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { AddMemberReq, AddMemberResp, add_member_usecase }

@[description: '添加平台团队成员。']
@[veb.OpenApiSummary('添加平台团队成员')]
@['/add_member'; post; veb.OpenApi('add_member_metadata')]
pub fn (app &PlatformTeam) add_member_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AddMemberReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := add_member_usecase(mut ctx, req, 'platform_operator') or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) add_member_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AddMemberReq](query: false)!
	operation.response[AddMemberResp](envelope: 'data')!
}
