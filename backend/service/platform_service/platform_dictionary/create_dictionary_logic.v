module platform_dictionary

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_platform { PfDictionary }
import common.api

// ═══ Handler ═══
@[description: '创建平台数据字典。']
@[veb.OpenApiSummary('创建平台数据字典')]
@['/create_dictionary'; post; veb.OpenApi('create_dictionary_metadata')]
pub fn (app &PlatformDictionary) create_dictionary_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateDictionaryReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_dictionary_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformDictionary) create_dictionary_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateDictionaryReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_dictionary_usecase(mut ctx Context, req CreateDictionaryReq) !dto.CreatedResp {
	create_dictionary_domain(&req)!
	return create_dictionary_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_dictionary_domain(req &CreateDictionaryReq) ! {
	if req.name == '' {
		return error('name is required')
	}
}

// ═══ DTO ═══
pub struct CreateDictionaryReq {
	name        string @[json: 'name'; description: '名称']
	code        string @[json: 'code'; description: '编码']
	description string @[json: 'description'; description: '描述']
}

// ═══ Repository ═══
fn create_dictionary_repo(mut ctx Context, req CreateDictionaryReq) !dto.CreatedResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	d := PfDictionary{
		id:          rand.uuid_v7()
		name:        req.name
		code:        req.code
		description: req.description
		status:      1
		created_at:  time.now()
		updated_at:  time.now()
	}
	sql db {
		insert d into PfDictionary
	} or { return error('Failed: ${err}') }
	return dto.CreatedResp{
		id:  d.id
		msg: 'Dictionary created'
	}
}
