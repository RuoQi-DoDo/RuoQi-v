module platform_api

import veb
import log
import model { Context }
import model.schema_platform { PfApi }
import common.api as capi

// ═══ Handler ═══
@[description: '查询平台 API 列表。']
@[veb.OpenApiSummary('查询平台 API 列表')]
@['/find_api_all'; post; veb.OpenApi('find_api_all_metadata')]
pub fn (app &PlatformApi) find_api_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_api_all_usecase(mut ctx) or {
		return ctx.json(capi.json_error(code: capi.err_common_server, msg: err.msg()))
	}
	return ctx.json(capi.json_success(data: result))
}

fn (app &PlatformApi) find_api_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]PfApi](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_api_all_usecase(mut ctx Context) ![]PfApi {
	return find_api_all_repo(mut ctx)
}

// ═══ Repository ═══
fn find_api_all_repo(mut ctx Context) ![]PfApi {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire scoped DB: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	apis := sql db {
		select from PfApi where del_flag == 0
	} or { return error('Failed: ${err}') }
	return apis
}
