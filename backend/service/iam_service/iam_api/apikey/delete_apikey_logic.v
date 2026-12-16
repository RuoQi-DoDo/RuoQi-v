module apikey

import dto
import veb
import log
import json2 as json
import model { Context }
import common.api
import model.schema_iam { IamApiKey }

@[description: '删除 API Key。']
@[veb.OpenApiSummary('删除 API Key')]
@['/delete'; post; veb.OpenApi('delete_apikey_metadata')]
pub fn (app &ApiKey) delete_apikey_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_apikey_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &ApiKey) delete_apikey_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[map[string]string](envelope: 'data')!
}

fn delete_apikey_usecase(mut ctx Context, req dto.IdReq) !map[string]string {
	if req.id.len == 0 {
		return error('id is required')
	}
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update IamApiKey set status = 2 where id == req.id && user_id == ctx.svc_iam.user_id
	}!
	return {
		'msg': 'API Key deleted successfully'
		'id':  req.id
	}
}
