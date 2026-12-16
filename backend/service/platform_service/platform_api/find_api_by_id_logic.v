module platform_api

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_platform { PfApi }
import common.api as capi

// ═══ Handler ═══
@[description: '查询平台 API 详情。']
@[veb.OpenApiSummary('查询平台 API 详情')]
@['/find_api_by_id'; post; veb.OpenApi('find_api_by_id_metadata')]
pub fn (app &PlatformApi) find_api_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(capi.json_error(code: capi.err_common_param_invalid, msg: err.msg()))
	}
	result := find_api_by_id_usecase(mut ctx, req) or {
		return ctx.json(capi.json_error(code: capi.err_common_server, msg: err.msg()))
	}
	return ctx.json(capi.json_success(data: result))
}

fn (app &PlatformApi) find_api_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[PfApi](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_api_by_id_usecase(mut ctx Context, req dto.IdReq) !PfApi {
	find_api_by_id_domain(&req)!
	return find_api_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_api_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn find_api_by_id_repo(mut ctx Context, req dto.IdReq) !PfApi {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire scoped DB: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	apis := sql db {
		select from PfApi where id == req.id && del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if apis.len == 0 {
		return error('API not found')
	}
	return apis[0]
}
