module platform_dictionary

import veb
import log
import json2 as json
import model { Context }
import model.schema_platform { PfDictionaryDetail }
import common.api

// ═══ Handler ═══
@[description: '按字典查询明细列表。']
@[veb.OpenApiSummary('按字典查询明细列表')]
@['/find_detail_by_dict'; post; veb.OpenApi('find_detail_by_dict_metadata')]
pub fn (app &PlatformDictionary) find_detail_by_dict_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindDetailByDictReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_detail_by_dict_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformDictionary) find_detail_by_dict_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FindDetailByDictReq](query: false)!
	operation.response[[]PfDictionaryDetail](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_detail_by_dict_usecase(mut ctx Context, req FindDetailByDictReq) ![]PfDictionaryDetail {
	find_detail_by_dict_domain(&req)!
	return find_detail_by_dict_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_detail_by_dict_domain(req &FindDetailByDictReq) ! {
	if req.dictionary_id == '' {
		return error('dictionary_id is required')
	}
}

// ═══ DTO ═══
pub struct FindDetailByDictReq {
	dictionary_id string @[json: 'dictionaryId'; description: '字典 ID']
}

// ═══ Repository ═══
fn find_detail_by_dict_repo(mut ctx Context, req FindDetailByDictReq) ![]PfDictionaryDetail {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	details := sql db {
		select from PfDictionaryDetail where dictionary_id == req.dictionary_id && del_flag == 0 order by sort
	} or { return error('Failed: ${err}') }
	return details
}
