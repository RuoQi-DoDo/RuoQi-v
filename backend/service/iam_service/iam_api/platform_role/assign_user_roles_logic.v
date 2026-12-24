module platform_role

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformUserRole, IamUser }
import common.api
import common.auth.realm as auth_realm

@[description: '设置平台运营账号的角色。']
@[veb.OpenApiSummary('设置平台运营账号的角色')]
@['/assign_user_roles'; post; veb.OpenApi('assign_user_roles_metadata')]
pub fn (app &PlatformRole) assign_user_roles_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AssignPlatformUserRolesReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	if req.user_id == '' {
		return ctx.json(api.json_error(
			code: api.err_common_param_invalid
			msg:  'user_id is required'
		))
	}
	mut db, conn := ctx.acquire_scoped() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	users := sql db {
		select from IamUser where id == req.user_id && realm == auth_realm.platform
		&& del_flag == 0 limit 1
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	if users.len == 0 || !auth_realm.is_platform(users[0].realm) {
		return ctx.json(api.json_error(
			code: api.err_common_param_invalid
			msg:  'target user is not a platform account'
		))
	}

	db.execute('BEGIN') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	sql db {
		delete from IamPlatformUserRole where user_id == req.user_id
	} or {
		db.execute('ROLLBACK') or {}
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	for role_id in req.role_ids {
		row := IamPlatformUserRole{
			user_id: req.user_id
			role_id: role_id
		}
		sql db {
			insert row into IamPlatformUserRole
		} or {
			db.execute('ROLLBACK') or {}
			return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
		}
	}
	db.execute('COMMIT') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	return ctx.json(api.json_success(data: dto.MsgResp{ msg: 'Platform user roles updated' }))
}

fn (app &PlatformRole) assign_user_roles_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AssignPlatformUserRolesReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

pub struct AssignPlatformUserRolesReq {
	user_id  string   @[json: 'userId']
	role_ids []string @[json: 'roleIds']
}
