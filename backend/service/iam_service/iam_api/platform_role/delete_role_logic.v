module platform_role

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_iam { IamPlatformRole }
import common.api

@[description: '删除平台角色。']
@[veb.OpenApiSummary('删除平台角色')]
@['/delete_role'; post; veb.OpenApi('delete_role_metadata')]
pub fn (app &PlatformRole) delete_role_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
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
	if roles[0].code == 'platform_super_admin' {
		return ctx.json(api.json_error(
			code: api.err_common_permission
			msg:  'default platform role cannot be deleted'
		))
	}
	sql db {
		update IamPlatformRole set del_flag = -1, deleted_at = time.now() where id == req.id
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	return ctx.json(api.json_success(data: dto.MsgResp{ msg: 'Platform role deleted' }))
}

fn (app &PlatformRole) delete_role_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}
