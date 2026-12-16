module file

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询本地文件列表。']
@[veb.OpenApiSummary('只读查询本地文件列表')]
@['/all'; get; veb.OpenApi('find_fms_file_all_read_metadata')]
pub fn (app &FileRead) find_fms_file_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FmsFileListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_file_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &FileRead) find_fms_file_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FmsFileListReq](query: false)!
	operation.response[FmsFileListResp](envelope: 'data')!
}
