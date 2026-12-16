module cloud_file_join_tag

import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询云文件标签关联。']
@[veb.OpenApiSummary('只读查询云文件标签关联')]
@['/all'; get; veb.OpenApi('find_fms_cloudfile_join_cloudtag_read_metadata')]
pub fn (app &CloudFileJoinTagRead) find_fms_cloudfile_join_cloudtag_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FmsCloudFileCloudFileTagListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_cloudfile_join_cloudtag_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &CloudFileJoinTagRead) find_fms_cloudfile_join_cloudtag_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[FmsCloudFileCloudFileTagListReq](query: false)!
	operation.response[FmsCloudFileCloudFileTagListResp](envelope: 'data')!
}
