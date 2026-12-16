module platform_role

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformRole }
import common.api

@[description: '更新平台角色。']
@[veb.OpenApiSummary('更新平台角色')]
@['/update_role'; post; veb.OpenApi('update_role_metadata')]
pub fn (app &PlatformRole) update_role_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[UpdatePlatformRoleReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	if req.id == '' {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: 'id is required'))
	}
	db, conn := ctx.acquire_scoped() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	roles := sql db {
		select from IamPlatformRole where id == req.id && del_flag == 0 limit 1
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	if roles.len == 0 {
		return ctx.json(api.json_error(code: api.err_common_not_found, msg: 'role not found'))
	}
	up_expr := {
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now(),
		if v := req.name {
			name == v
		},
		if v := req.description {
			description == v
		},
		if v := req.status {
			status == v
		},
	}
	sql db {
		dynamic update IamPlatformRole set up_expr where id == req.id
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	return ctx.json(api.json_success(data: dto.MsgResp{ msg: 'Platform role updated' }))
}

fn (app &PlatformRole) update_role_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdatePlatformRoleReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

pub struct UpdatePlatformRoleReq {
	id          string  @[json: 'id']
	name        ?string @[json: 'name']
	description ?string @[json: 'description']
	status      ?u8     @[json: 'status']
}
