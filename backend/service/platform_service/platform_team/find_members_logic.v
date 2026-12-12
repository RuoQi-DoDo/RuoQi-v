module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { FindMembersReq, find_members_usecase }

@[description: '查询平台团队成员。']
@['/find_members'; post]
pub fn (app &PlatformTeam) find_members_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindMembersReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_members_usecase(mut ctx, req, 'platform_operator') or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}
