module cloud_file

import dto
import veb
import log
import time
import json2 as json
import model.schema_fms { FmsCloudFile }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 查询云文件详情。']
@[veb.OpenApiSummary('按 ID 查询云文件详情')]
@['/by_id'; post; veb.OpenApi('find_fms_cloud_file_by_id_metadata')]
pub fn (app &CloudFile) find_fms_cloud_file_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_fms_cloud_file_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &CloudFile) find_fms_cloud_file_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[FmsCloudFileByIdResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_fms_cloud_file_by_id_usecase(mut ctx Context, req dto.IdReq) !FmsCloudFileByIdResp {
	find_fms_cloud_file_by_id_domain(&req)!
	return find_fms_cloud_file_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_fms_cloud_file_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('cloud file id is required')
	}
}

// ═══ DTO ═══

pub struct FmsCloudFileByIdResp {
	data FmsCloudFileData @[description: '响应数据']
}

// ═══ Repository ═══
fn find_fms_cloud_file_by_id_repo(mut ctx Context, req dto.IdReq) !FmsCloudFileByIdResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	files := sql db {
		select from FmsCloudFile where id == req.id && del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }

	if files.len == 0 {
		return error('FmsCloudFile not found')
	}

	row := files[0]
	return FmsCloudFileByIdResp{
		data: FmsCloudFileData{
			id:                           row.id
			name:                         row.name
			url:                          row.url
			size:                         row.size
			file_type:                    row.file_type
			user_id:                      row.user_id
			cloud_file_storage_providers: row.cloud_file_storage_providers
			status:                       row.status
			creator_id:                   row.creator_id
			updater_id:                   row.updater_id
			created_at:                   row.created_at.format_ss()
			updated_at:                   row.updated_at.format_ss()
			deleted_at:                   (row.deleted_at or { time.Time{} }).format_ss()
		}
	}
}
