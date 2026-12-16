module team_department

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_team { TmDepartment }
import common.api

// ═══ Handler ═══
@[description: '创建团队部门。']
@[veb.OpenApiSummary('创建团队部门')]
@['/create_department'; post; veb.OpenApi('create_department_metadata')]
pub fn (app &TeamDepartment) create_department_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateDepartmentReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_department_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamDepartment) create_department_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateDepartmentReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_department_usecase(mut ctx Context, req CreateDepartmentReq) !dto.CreatedResp {
	create_department_domain(&req)!
	return create_department_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_department_domain(req &CreateDepartmentReq) ! {
	if req.name == '' {
		return error('name is required')
	}
	if req.team_id == '' {
		return error('team_id is required')
	}
}

// ═══ DTO ═══
pub struct CreateDepartmentReq {
	team_id     string @[json: 'teamId'; description: '团队 ID']
	parent_id   string @[json: 'parentId'; description: '父级 ID']
	name        string @[json: 'name'; description: '名称']
	code        string @[json: 'code'; description: '编码']
	description string @[json: 'description'; description: '描述']
	sort        u32    @[json: 'sort'; description: '排序值，数字越小越靠前']
}

// ═══ Repository ═══
fn create_department_repo(mut ctx Context, req CreateDepartmentReq) !dto.CreatedResp {
	ctx.scope_sc.team_id = req.team_id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	d := TmDepartment{
		id:          rand.uuid_v7()
		team_id:     req.team_id
		parent_id:   req.parent_id
		name:        req.name
		code:        req.code
		description: req.description
		sort:        req.sort
		status:      1
		created_at:  time.now()
		updated_at:  time.now()
	}
	sql db {
		insert d into TmDepartment
	} or { return error('Failed: ${err}') }
	return dto.CreatedResp{
		id:  d.id
		msg: 'Department created'
	}
}
