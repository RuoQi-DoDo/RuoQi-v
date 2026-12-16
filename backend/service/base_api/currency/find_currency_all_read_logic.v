module currency

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询基础货币。']
@[veb.OpenApiSummary('只读查询基础货币')]
@['/all'; get; veb.OpenApi('find_currency_all_read_metadata')]
pub fn (app &CurrencyRead) find_currency_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CurrencyListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_currency_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &CurrencyRead) find_currency_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CurrencyListReq](query: false)!
	operation.response[CurrencyListResp](envelope: 'data')!
}
