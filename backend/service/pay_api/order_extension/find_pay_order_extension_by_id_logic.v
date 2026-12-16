module order_extension

import dto
import veb
import log
import json2 as json
import model.schema_pay { PayOrderExtension }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 查询订单扩展详情。']
@[veb.OpenApiSummary('按 ID 查询订单扩展详情')]
@['/by_id'; post; veb.OpenApi('find_pay_order_extension_by_id_metadata')]
pub fn (app &OrderExtension) find_pay_order_extension_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_pay_order_extension_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &OrderExtension) find_pay_order_extension_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[PayOrderExtension](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_pay_order_extension_by_id_usecase(mut ctx Context, req dto.IdReq) !PayOrderExtension {
	find_pay_order_extension_by_id_domain(&req)!
	return find_pay_order_extension_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_pay_order_extension_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('order extension id is required')
	}
}

// ═══ Repository ═══
fn find_pay_order_extension_by_id_repo(mut ctx Context, req dto.IdReq) !PayOrderExtension {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	extensions := sql db {
		select from PayOrderExtension where id == req.id limit 1
	} or { return error('Failed: ${err}') }

	if extensions.len == 0 {
		return error('PayOrderExtension not found')
	}

	return extensions[0]
}
