module iam_token

import veb
import log
import model { Context }
import model.schema_iam { IamToken }
import common.api

// ═══ Handler ═══
@[description: '查询令牌列表。']
@[veb.OpenApiSummary('查询令牌列表')]
@['/find_token_all'; post; veb.OpenApi('find_token_all_metadata')]
pub fn (app &Token) find_token_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_token_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Token) find_token_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]IamToken](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_token_all_usecase(mut ctx Context) ![]IamToken {
	return find_token_all_repo(mut ctx)
}

// ═══ Repository ═══
fn find_token_all_repo(mut ctx Context) ![]IamToken {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	tokens := sql db {
		select from IamToken
	} or { return error('Failed: ${err}') }
	return tokens
}
