module platform_role

import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformUserRole }
import common.api

@[description: '查询平台运营账号的角色。']
@['/find_user_roles'; post]
pub fn (app &PlatformRole) find_user_roles_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindPlatformUserRolesReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	if req.user_id == '' {
		return ctx.json(api.json_error(
			code: api.err_common_param_invalid
			msg:  'user_id is required'
		))
	}
	db, conn := ctx.dbpool.acquire() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	rows := sql db {
		select from IamPlatformUserRole where user_id == req.user_id
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	return ctx.json(api.json_success(
		data: PlatformUserRolesResp{
			role_ids: rows.map(it.role_id)
		}
	))
}

pub struct FindPlatformUserRolesReq {
	user_id string @[json: 'userId']
}

pub struct PlatformUserRolesResp {
	role_ids []string @[json: 'roleIds']
}
