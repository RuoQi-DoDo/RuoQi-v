module refund

import dto
import time
import veb
import log
import json2 as json
import model.schema_pay { PayRefund }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '删除退款。']
@[veb.OpenApiSummary('删除退款')]
@['/delete'; post; veb.OpenApi('delete_pay_refund_metadata')]
pub fn (app &Refund) delete_pay_refund_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.DeleteIdsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := delete_pay_refund_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Refund) delete_pay_refund_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.DeleteIdsReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_pay_refund_usecase(mut ctx Context, req dto.DeleteIdsReq) !dto.MsgResp {
	delete_pay_refund_domain(&req)!
	return delete_pay_refund_repo(mut ctx, req.ids)
}

// ═══ Domain ═══
fn delete_pay_refund_domain(req &dto.DeleteIdsReq) ! {
	if req.ids.len == 0 {
		return error('No PayRefund ids provided')
	}
}

// ═══ Repository ═══
fn delete_pay_refund_repo(mut ctx Context, ids []string) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	sql db {
		update PayRefund set del_flag = -1, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where id in ids && del_flag == 0
	} or { return error('Failed to soft-delete pay refund: ${err}') }

	return dto.MsgResp{
		msg: '${ids.len} PayRefund(s) deleted successfully'
	}
}
