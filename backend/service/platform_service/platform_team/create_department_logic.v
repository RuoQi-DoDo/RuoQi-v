module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_department { CreateDepartmentReq, create_department_usecase }

@[description: '创建平台团队部门。']
@['/create_department'; post]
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
