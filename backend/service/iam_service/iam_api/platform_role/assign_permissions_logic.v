module platform_role

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformRole, IamPlatformRoleApi, IamPlatformRoleMenu }
import common.api

@[description: '设置平台角色的 API 和菜单权限。']
@[veb.OpenApiSummary('设置平台角色的 API 和菜单权限')]
@['/assign_permissions'; post; veb.OpenApi('assign_permissions_metadata')]
pub fn (app &PlatformRole) assign_permissions_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AssignPlatformPermissionsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	if req.role_id == '' {
		return ctx.json(api.json_error(
			code: api.err_common_param_invalid
			msg:  'role_id is required'
		))
	}
	mut db, conn := ctx.dbpool.acquire() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	roles := sql db {
		select from IamPlatformRole where id == req.role_id && del_flag == 0 limit 1
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	if roles.len == 0 {
		return ctx.json(api.json_error(code: api.err_common_not_found, msg: 'role not found'))
	}
	if roles[0].code == 'platform_super_admin' {
		return ctx.json(api.json_error(
			code: api.err_common_permission
			msg:  'default platform role permissions are implicit'
		))
	}

	db.execute('BEGIN') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	sql db {
		delete from IamPlatformRoleApi where role_id == req.role_id
	} or {
		db.execute('ROLLBACK') or {}
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	sql db {
		delete from IamPlatformRoleMenu where role_id == req.role_id
	} or {
		db.execute('ROLLBACK') or {}
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	for api_id in req.api_ids {
		row := IamPlatformRoleApi{
			role_id: req.role_id
			api_id:  api_id
		}
		sql db {
			insert row into IamPlatformRoleApi
		} or {
			db.execute('ROLLBACK') or {}
			return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
		}
	}
	for menu_id in req.menu_ids {
		row := IamPlatformRoleMenu{
			role_id: req.role_id
			menu_id: menu_id
		}
		sql db {
			insert row into IamPlatformRoleMenu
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
	return ctx.json(api.json_success(data: dto.MsgResp{ msg: 'Platform role permissions updated' }))
}

fn (app &PlatformRole) assign_permissions_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AssignPlatformPermissionsReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

pub struct AssignPlatformPermissionsReq {
	role_id  string   @[json: 'roleId']
	api_ids  []string @[json: 'apiIds']
	menu_ids []string @[json: 'menuIds']
}
