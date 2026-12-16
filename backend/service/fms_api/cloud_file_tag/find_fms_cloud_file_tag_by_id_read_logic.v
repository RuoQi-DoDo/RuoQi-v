module cloud_file_tag

import dto
import veb
import log
import json2 as json
import model { Context }
import common.api

@[description: '只读查询云文件标签详情。']
@[veb.OpenApiSummary('只读查询云文件标签详情')]
@['/by_id'; post; veb.OpenApi('find_fms_cloud_file_tag_by_id_read_metadata')]
pub fn (app &CloudFileTagRead) find_fms_cloud_file_tag_by_id_read_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_fms_cloud_file_tag_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &CloudFileTagRead) find_fms_cloud_file_tag_by_id_read_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[FmsCloudFileTagByIdResp](envelope: 'data')!
}
