module demo_order

import dto
import veb
import log
import json2 as json
import model.schema_pay { PayDemoOrder }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 查询示例订单详情。']
@[veb.OpenApiSummary('按 ID 查询示例订单详情')]
@['/by_id'; post; veb.OpenApi('find_pay_demo_order_by_id_metadata')]
pub fn (app &DemoOrder) find_pay_demo_order_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_pay_demo_order_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &DemoOrder) find_pay_demo_order_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[PayDemoOrder](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_pay_demo_order_by_id_usecase(mut ctx Context, req dto.IdReq) !PayDemoOrder {
	find_pay_demo_order_by_id_domain(&req)!
	return find_pay_demo_order_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_pay_demo_order_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('demo order id is required')
	}
}

// ═══ Repository ═══
fn find_pay_demo_order_by_id_repo(mut ctx Context, req dto.IdReq) !PayDemoOrder {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	orders := sql db {
		select from PayDemoOrder where id == req.id limit 1
	} or { return error('Failed: ${err}') }

	if orders.len == 0 {
		return error('PayDemoOrder not found')
	}

	return orders[0]
}
