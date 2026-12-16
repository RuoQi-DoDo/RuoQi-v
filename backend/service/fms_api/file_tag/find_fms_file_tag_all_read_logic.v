module file_tag

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询文件标签。']
@[veb.OpenApiSummary('只读查询文件标签')]
@['/all'; get; veb.OpenApi('find_fms_file_tag_all_read_metadata')]
pub fn (app &FileTagRead) find_fms_file_tag_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FmsFileTagListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_file_tag_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &FileTagRead) find_fms_file_tag_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FmsFileTagListReq](query: false)!
	operation.response[FmsFileTagListResp](envelope: 'data')!
}
