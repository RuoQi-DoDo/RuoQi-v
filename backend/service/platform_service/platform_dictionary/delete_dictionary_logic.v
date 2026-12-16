module platform_dictionary

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_platform { PfDictionary }
import common.api

// ═══ Handler ═══
@[description: '删除平台数据字典。']
@[veb.OpenApiSummary('删除平台数据字典')]
@['/delete_dictionary'; post; veb.OpenApi('delete_dictionary_metadata')]
pub fn (app &PlatformDictionary) delete_dictionary_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_dictionary_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformDictionary) delete_dictionary_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_dictionary_usecase(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	delete_dictionary_domain(&req)!
	return delete_dictionary_repo(mut ctx, req)
}

// ═══ Domain ═══
fn delete_dictionary_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn delete_dictionary_repo(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update PfDictionary set del_flag = -1 where id == req.id
	}!
	return dto.MsgResp{
		msg: 'Dictionary deleted'
	}
}
