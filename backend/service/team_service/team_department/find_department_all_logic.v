module team_department

import veb
import log
import json2 as json
import model { Context }
import model.schema_team { TmDepartment }
import common.api

// ═══ Handler ═══
@[description: '查询部门列表。']
@[veb.OpenApiSummary('查询部门列表')]
@['/find_department_all'; post; veb.OpenApi('find_department_all_metadata')]
pub fn (app &TeamDepartment) find_department_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindDepartmentAllReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_department_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamDepartment) find_department_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindDepartmentAllReq](query: false)!
	operation.response[[]TmDepartment](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_department_all_usecase(mut ctx Context, req FindDepartmentAllReq) ![]TmDepartment {
	return find_department_all_repo(mut ctx, req)
}

// ═══ DTO ═══
pub struct FindDepartmentAllReq {
	team_id string @[json: 'teamId'; description: '团队 ID']
}

// ═══ Repository ═══
fn find_department_all_repo(mut ctx Context, req FindDepartmentAllReq) ![]TmDepartment {
	ctx.scope_sc.team_id = req.team_id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	return sql db {
		select from TmDepartment where team_id == req.team_id && del_flag == 0 order by sort
	} or { return error('Failed: ${err}') }
}
