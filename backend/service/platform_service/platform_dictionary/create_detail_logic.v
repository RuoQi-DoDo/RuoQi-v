module platform_dictionary

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_platform { PfDictionaryDetail }
import common.api

// ═══ Handler ═══
@[description: '创建平台数据字典。']
@[veb.OpenApiSummary('创建平台数据字典')]
@['/create_detail'; post; veb.OpenApi('create_detail_metadata')]
pub fn (app &PlatformDictionary) create_detail_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateDetailReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_detail_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformDictionary) create_detail_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateDetailReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_detail_usecase(mut ctx Context, req CreateDetailReq) !dto.CreatedResp {
	create_detail_domain(&req)!
	return create_detail_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_detail_domain(req &CreateDetailReq) ! {
	if req.dictionary_id == '' {
		return error('dictionary_id is required')
	}
}

// ═══ DTO ═══
pub struct CreateDetailReq {
	dictionary_id string @[json: 'dictionaryId'; description: '字典 ID']
	label         string @[json: 'label'; description: '显示标签']
	value         string @[json: 'value'; description: '值']
	sort          u32    @[json: 'sort'; description: '排序值，数字越小越靠前']
}

// ═══ Repository ═══
fn create_detail_repo(mut ctx Context, req CreateDetailReq) !dto.CreatedResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	d := PfDictionaryDetail{
		id:            rand.uuid_v7()
		dictionary_id: req.dictionary_id
		label:         req.label
		value:         req.value
		sort:          req.sort
		status:        1
		created_at:    time.now()
		updated_at:    time.now()
	}
	sql db {
		insert d into PfDictionaryDetail
	} or { return error('Failed: ${err}') }
	return dto.CreatedResp{
		id:  d.id
		msg: 'Detail created'
	}
}
