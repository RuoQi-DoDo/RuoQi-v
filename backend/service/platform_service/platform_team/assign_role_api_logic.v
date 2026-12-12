module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { AssignRoleApiReq, assign_role_api_usecase }

@[description: '为平台团队角色分配 API。']
@['/assign_role_api'; post]
pub fn (app &PlatformTeam) assign_role_api_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AssignRoleApiReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := assign_role_api_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}
