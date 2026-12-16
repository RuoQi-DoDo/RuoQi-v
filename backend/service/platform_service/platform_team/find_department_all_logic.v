module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_department { FindDepartmentAllReq, find_department_all_usecase }
import model.schema_team { TmDepartment }

@[description: '查询平台团队部门。']
@[veb.OpenApiSummary('查询平台团队部门')]
@['/find_department_all'; post; veb.OpenApi('find_department_all_metadata')]
pub fn (app &PlatformTeam) find_department_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindDepartmentAllReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_department_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) find_department_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindDepartmentAllReq](query: false)!
	operation.response[[]TmDepartment](envelope: 'data')!
}
