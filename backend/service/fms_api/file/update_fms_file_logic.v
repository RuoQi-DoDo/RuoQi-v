module file

import dto
import veb
import log
import time
import json2 as json
import model.schema_fms { FmsFile }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '更新File。']
@[veb.OpenApiSummary('更新File')]
@['/update'; post; veb.OpenApi('update_fms_file_metadata')]
pub fn (app &File) update_fms_file_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[UpdateFmsFileReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := update_fms_file_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &File) update_fms_file_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateFmsFileReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_fms_file_usecase(mut ctx Context, req UpdateFmsFileReq) !dto.MsgResp {
	update_fms_file_domain(&req)!
	return update_fms_file_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_fms_file_domain(req &UpdateFmsFileReq) ! {
	if req.id == '' {
		return error('file id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateFmsFileReq {
	id        string  @[json: 'id'; description: '唯一标识']
	name      ?string @[json: 'name'; description: '名称']
	file_type ?u8     @[json: 'fileType'; description: '文件类型']
	size      ?u64    @[json: 'size'; description: '大小']
	path      ?string @[json: 'path'; description: '路径']
	md5       ?string @[json: 'md5'; description: 'MD5 校验值']
	status    ?u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
}

// ═══ Repository ═══
fn update_fms_file_repo(mut ctx Context, req UpdateFmsFileReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	existing := sql db {
		select from FmsFile where id == req.id && del_flag == 0 limit 1
	} or { return error('Failed to check existence: ${err}') }
	if existing.len == 0 {
		return error('FmsFile with id ${req.id} not found')
	}

	// vfmt off
	up_expr := {
		if v := req.name {
			name == v
		},
		if v := req.file_type {
			file_type == v
		},
		if v := req.size {
			size == v
		},
		if v := req.path {
			path == v
		},
		if v := req.md5 {
			md5 == v
		},
		if v := req.status {
			status == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on

	sql db {
		dynamic update FmsFile set up_expr where id == req.id && del_flag == 0
	} or { return error('Failed to execute SQL query: ${err}') }

	return dto.MsgResp{
		msg: 'FmsFile updated successfully'
	}
}
