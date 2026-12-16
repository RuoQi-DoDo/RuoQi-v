module cloud_file

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询云文件列表。']
@[veb.OpenApiSummary('只读查询云文件列表')]
@['/all'; get; veb.OpenApi('find_fms_cloud_file_all_read_metadata')]
pub fn (app &CloudFileRead) find_fms_cloud_file_all_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FmsCloudFileListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_cloud_file_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &CloudFileRead) find_fms_cloud_file_all_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FmsCloudFileListReq](query: false)!
	operation.response[FmsCloudFileListResp](envelope: 'data')!
}
