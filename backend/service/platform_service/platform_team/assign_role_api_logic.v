module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { AssignRoleApiReq, assign_role_api_usecase }
import dto

@[description: '为平台团队角色分配 API。']
@[veb.OpenApiSummary('为平台团队角色分配 API')]
@['/assign_role_api'; post; veb.OpenApi('assign_role_api_metadata')]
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

fn (app &PlatformTeam) assign_role_api_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AssignRoleApiReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}
