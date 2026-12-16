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
@[description: '更新云文件。']
@[veb.OpenApiSummary('更新云文件')]
@['/update'; post; veb.OpenApi('update_fms_cloud_file_metadata')]
pub fn (app &CloudFile) update_fms_cloud_file_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[UpdateFmsCloudFileReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := update_fms_cloud_file_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &CloudFile) update_fms_cloud_file_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateFmsCloudFileReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_fms_cloud_file_usecase(mut ctx Context, req UpdateFmsCloudFileReq) !dto.MsgResp {
	update_fms_cloud_file_domain(&req)!
	return update_fms_cloud_file_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_fms_cloud_file_domain(req &UpdateFmsCloudFileReq) ! {
	if req.id == '' {
		return error('cloud file id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateFmsCloudFileReq {
	id                           string  @[json: 'id'; description: '唯一标识']
	name                         ?string @[json: 'name'; description: '名称']
	url                          ?string @[json: 'url'; description: '资源地址']
	file_type                    ?u8     @[json: 'fileType'; description: '文件类型']
	cloud_file_storage_providers ?string @[json: 'cloudFileStorageProviders'; description: '云文件存储提供商 ID']
	status                       ?u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
}

// ═══ Repository ═══
fn update_fms_cloud_file_repo(mut ctx Context, req UpdateFmsCloudFileReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	existing := sql db {
		select from FmsCloudFile where id == req.id && del_flag == 0 limit 1
	} or { return error('Failed to check existence: ${err}') }
	if existing.len == 0 {
		return error('FmsCloudFile with id ${req.id} not found')
	}

	// vfmt off
	up_expr := {
		if v := req.name {
			name == v
		},
		if v := req.url {
			url == v
		},
		if v := req.file_type {
			file_type == v
		},
		if v := req.cloud_file_storage_providers {
			cloud_file_storage_providers == v
		},
		if v := req.status {
			status == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on

	sql db {
		dynamic update FmsCloudFile set up_expr where id == req.id && del_flag == 0
	} or { return error('Failed to execute SQL query: ${err}') }

	return dto.MsgResp{
		msg: 'FmsCloudFile updated successfully'
	}
}
