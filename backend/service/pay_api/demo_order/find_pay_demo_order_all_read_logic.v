module demo_order

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询示例订单。']
@[veb.OpenApiSummary('只读查询示例订单')]
@['/all'; get; veb.OpenApi('find_pay_demo_order_all_read_metadata')]
pub fn (app &DemoOrderRead) find_pay_demo_order_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[PayDemoOrderListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_pay_demo_order_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &DemoOrderRead) find_pay_demo_order_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[PayDemoOrderListReq](query: false)!
	operation.response[PayDemoOrderListResp](envelope: 'data')!
}
