module platform_api

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_platform { PfApi }
import common.api as capi

// ═══ Handler ═══
@[description: '删除平台接口。']
@[veb.OpenApiSummary('删除平台接口')]
@['/delete_api'; post; veb.OpenApi('delete_api_metadata')]
pub fn (app &PlatformApi) delete_api_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(capi.json_error(code: capi.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_api_usecase(mut ctx, req) or {
		return ctx.json(capi.json_error(code: capi.err_common_server, msg: err.msg()))
	}
	return ctx.json(capi.json_success(data: result))
}

fn (app &PlatformApi) delete_api_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_api_usecase(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	delete_api_domain(&req)!
	return delete_api_repo(mut ctx, req)
}

// ═══ Domain ═══
fn delete_api_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn delete_api_repo(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire scoped DB: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update PfApi set del_flag = -1 where id == req.id
	}!
	return dto.MsgResp{
		msg: 'API deleted'
	}
}
