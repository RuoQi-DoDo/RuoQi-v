module order_extension

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询订单扩展。']
@[veb.OpenApiSummary('只读查询订单扩展')]
@['/all'; get; veb.OpenApi('find_pay_order_extension_all_read_metadata')]
pub fn (app &OrderExtensionRead) find_pay_order_extension_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[PayOrderExtensionListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_pay_order_extension_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &OrderExtensionRead) find_pay_order_extension_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[PayOrderExtensionListReq](query: false)!
	operation.response[PayOrderExtensionListResp](envelope: 'data')!
}
