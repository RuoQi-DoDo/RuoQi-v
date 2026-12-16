module platform_role

import veb
import log
import model { Context }
import model.schema_iam { IamPlatformRole }
import common.api

@[description: '查询平台角色列表。']
@[veb.OpenApiSummary('查询平台角色列表')]
@['/find_role_all'; post; veb.OpenApi('find_role_all_metadata')]
pub fn (app &PlatformRole) find_role_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	db, conn := ctx.acquire_scoped() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  '${err}'
		))
	}
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	roles := sql db {
		select from IamPlatformRole where del_flag == 0 order by created_at asc
	} or { return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}')) }
	return ctx.json(api.json_success(data: roles))
}

fn (app &PlatformRole) find_role_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]IamPlatformRole](envelope: 'data')!
}
