module currency

import dto
import time
import veb
import log
import json2 as json
import model.schema_base { BaseCurrency }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 列表软删除基础货币。']
@[veb.OpenApiSummary('按 ID 列表软删除基础货币')]
@['/delete'; post; veb.OpenApi('delete_currency_metadata')]
pub fn (app &Currency) delete_currency_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.DeleteIdsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	// Usecase 执行
	result := delete_currency_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Currency) delete_currency_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.DeleteIdsReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_currency_usecase(mut ctx Context, req dto.DeleteIdsReq) !dto.MsgResp {
	// Domain 校验
	delete_currency_domain(&req)!

	// Repository 执行删除
	return delete_currency_repo(mut ctx, req.ids)
}

// ═══ Domain ═══
fn delete_currency_domain(req &dto.DeleteIdsReq) ! {
	if req.ids.len == 0 {
		return error('No Currency ids provided')
	}
}

// ═══ Repository ═══
fn delete_currency_repo(mut ctx Context, currency_ids []string) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	sql db {
		update BaseCurrency set del_flag = -1, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where id in currency_ids && del_flag == 0
	} or { return error('Failed to soft-delete currency: ${err}') }

	return dto.MsgResp{
		msg: '${currency_ids} token(s) deleted successfully'
	}
}
