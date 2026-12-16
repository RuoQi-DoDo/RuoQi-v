module file_tag

import dto
import veb
import log
import time
import json2 as json
import model.schema_fms { FmsFileTag }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 查询文件标签详情。']
@[veb.OpenApiSummary('按 ID 查询文件标签详情')]
@['/by_id'; post; veb.OpenApi('find_fms_file_tag_by_id_metadata')]
pub fn (app &FileTag) find_fms_file_tag_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_fms_file_tag_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &FileTag) find_fms_file_tag_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[FmsFileTagByIdResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_fms_file_tag_by_id_usecase(mut ctx Context, req dto.IdReq) !FmsFileTagByIdResp {
	find_fms_file_tag_by_id_domain(&req)!
	return find_fms_file_tag_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_fms_file_tag_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('tag id is required')
	}
}

// ═══ DTO ═══

pub struct FmsFileTagByIdResp {
	data FmsFileTagData @[description: '响应数据']
}

// ═══ Repository ═══
fn find_fms_file_tag_by_id_repo(mut ctx Context, req dto.IdReq) !FmsFileTagByIdResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	tags := sql db {
		select from FmsFileTag where id == req.id && del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }

	if tags.len == 0 {
		return error('FmsFileTag not found')
	}

	row := tags[0]
	return FmsFileTagByIdResp{
		data: FmsFileTagData{
			id:         row.id
			name:       row.name
			remark:     row.remark
			status:     row.status
			creator_id: row.creator_id
			updater_id: row.updater_id
			created_at: row.created_at.format_ss()
			updated_at: row.updated_at.format_ss()
			deleted_at: (row.deleted_at or { time.Time{} }).format_ss()
		}
	}
}
