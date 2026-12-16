module storage_provider

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询存储提供商。']
@[veb.OpenApiSummary('只读查询存储提供商')]
@['/all'; get; veb.OpenApi('find_fms_storage_provider_all_read_metadata')]
pub fn (app &StorageProviderRead) find_fms_storage_provider_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FmsStorageProviderListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_storage_provider_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &StorageProviderRead) find_fms_storage_provider_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FmsStorageProviderListReq](query: false)!
	operation.response[FmsStorageProviderListResp](envelope: 'data')!
}
