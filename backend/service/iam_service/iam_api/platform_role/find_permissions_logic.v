module platform_role

import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformRoleApi, IamPlatformRoleMenu }
import common.api

@[description: '查询平台角色的 API 和菜单权限。']
@[veb.OpenApiSummary('查询平台角色的 API 和菜单权限')]
@['/find_permissions'; post; veb.OpenApi('find_permissions_metadata')]
pub fn (app &PlatformRole) find_permissions_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindPlatformPermissionsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	if req.role_id == '' {
		return ctx.json(api.json_error(
			code: api.err_common_param_invalid
			msg:  'role_id is required'
		))
	}
	db, conn := ctx.dbpool.acquire() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	api_rows := sql db {
		select from IamPlatformRoleApi where role_id == req.role_id
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	menu_rows := sql db {
		select from IamPlatformRoleMenu where role_id == req.role_id
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	return ctx.json(api.json_success(
		data: PlatformPermissionsResp{
			api_ids:  api_rows.map(it.api_id)
			menu_ids: menu_rows.map(it.menu_id)
		}
	))
}

fn (app &PlatformRole) find_permissions_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindPlatformPermissionsReq](query: false)!
	operation.response[PlatformPermissionsResp](envelope: 'data')!
}

pub struct FindPlatformPermissionsReq {
	role_id string @[json: 'roleId']
}

pub struct PlatformPermissionsResp {
	api_ids  []string @[json: 'apiIds']
	menu_ids []string @[json: 'menuIds']
}
