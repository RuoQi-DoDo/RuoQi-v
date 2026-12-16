module platform_role

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformRole }
import common.api

@[description: '创建平台角色。']
@[veb.OpenApiSummary('创建平台角色')]
@['/create_role'; post; veb.OpenApi('create_role_metadata')]
pub fn (app &PlatformRole) create_role_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreatePlatformRoleReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	if req.code == '' || req.name == '' {
		return ctx.json(api.json_error(
			code: api.err_common_param_invalid
			msg:  'code and name are required'
		))
	}
	db, conn := ctx.acquire_scoped() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	existing := sql db {
		select from IamPlatformRole where code == req.code && del_flag == 0 limit 1
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	if existing.len > 0 {
		return ctx.json(api.json_error(
			code: api.err_common_conflict
			msg:  'role code already exists'
		))
	}
	role := IamPlatformRole{
		id:          rand.uuid_v7()
		code:        req.code
		name:        req.name
		description: req.description
		status:      if req.status == 0 { 1 } else { req.status }
		creator_id:  ctx.svc_iam.user_id
		created_at:  time.now()
		updated_at:  time.now()
	}
	sql db {
		insert role into IamPlatformRole
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	return ctx.json(api.json_success(
		data: dto.CreatedResp{
			id:  role.id
			msg: 'Platform role created'
		}
	))
}

fn (app &PlatformRole) create_role_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreatePlatformRoleReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

pub struct CreatePlatformRoleReq {
	code        string @[json: 'code']
	name        string @[json: 'name']
	description string @[json: 'description']
	status      u8     @[json: 'status']
}
