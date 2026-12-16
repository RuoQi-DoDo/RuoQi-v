module cloud_file_tag

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询云文件标签。']
@[veb.OpenApiSummary('只读查询云文件标签')]
@['/all'; get; veb.OpenApi('find_fms_cloud_file_tag_all_read_metadata')]
pub fn (app &CloudFileTagRead) find_fms_cloud_file_tag_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FmsCloudFileTagListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_cloud_file_tag_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &CloudFileTagRead) find_fms_cloud_file_tag_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FmsCloudFileTagListReq](query: false)!
	operation.response[FmsCloudFileTagListResp](envelope: 'data')!
}
