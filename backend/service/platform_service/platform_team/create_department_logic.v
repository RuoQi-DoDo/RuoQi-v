module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_department { CreateDepartmentReq, create_department_usecase }
import dto

@[description: '创建平台团队部门。']
@[veb.OpenApiSummary('创建平台团队部门')]
@['/create_department'; post; veb.OpenApi('create_department_metadata')]
pub fn (app &PlatformTeam) create_department_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateDepartmentReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_department_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) create_department_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateDepartmentReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}
