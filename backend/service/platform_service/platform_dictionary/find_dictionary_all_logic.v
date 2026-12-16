module platform_dictionary

import veb
import log
import model { Context }
import model.schema_platform { PfDictionary }
import common.api

// ═══ Handler ═══
@[description: '查询字典列表。']
@[veb.OpenApiSummary('查询字典列表')]
@['/find_dictionary_all'; post; veb.OpenApi('find_dictionary_all_metadata')]
pub fn (app &PlatformDictionary) find_dictionary_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_dictionary_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformDictionary) find_dictionary_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]PfDictionary](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_dictionary_all_usecase(mut ctx Context) ![]PfDictionary {
	return find_dictionary_all_repo(mut ctx)
}

// ═══ Repository ═══
fn find_dictionary_all_repo(mut ctx Context) ![]PfDictionary {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	dicts := sql db {
		select from PfDictionary where del_flag == 0
	} or { return error('Failed: ${err}') }
	return dicts
}
