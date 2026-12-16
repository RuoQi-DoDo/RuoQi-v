module platform_api

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_platform { PfApi }
import common.api as capi

// ═══ Handler ═══
@[description: '创建平台接口。']
@[veb.OpenApiSummary('创建平台接口')]
@['/create_api'; post; veb.OpenApi('create_api_metadata')]
pub fn (app &PlatformApi) create_api_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateApiReq](ctx.req.data) or {
		return ctx.json(capi.json_error(code: capi.err_common_param_invalid, msg: err.msg()))
	}
	result := create_api_usecase(mut ctx, req) or {
		return ctx.json(capi.json_error(
			code: capi.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(capi.json_success(data: result))
}

fn (app &PlatformApi) create_api_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateApiReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_api_usecase(mut ctx Context, req CreateApiReq) !dto.CreatedResp {
	create_api_domain(&req)!
	return create_api_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_api_domain(req &CreateApiReq) ! {
	if req.path == '' {
		return error('path is required')
	}
}

// ═══ DTO ═══
pub struct CreateApiReq {
	path         string  @[json: 'path'; description: '路径']
	description  ?string @[json: 'description'; description: '描述']
	api_group    string  @[json: 'apiGroup'; description: 'API 分组']
	service_name string  @[json: 'serviceName'; description: '服务名称']
	method       string  @[json: 'method'; description: 'HTTP 方法']
	is_required  u8      @[json: 'isRequired'; description: '是否必填']
}

// ═══ Repository ═══
fn create_api_repo(mut ctx Context, req CreateApiReq) !dto.CreatedResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire scoped DB: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	api := PfApi{
		id:           rand.uuid_v7()
		path:         req.path
		description:  req.description
		api_group:    req.api_group
		service_name: req.service_name
		method:       req.method
		is_required:  req.is_required
		status:       1
		created_at:   time.now()
		updated_at:   time.now()
	}
	sql db {
		insert api into PfApi
	} or { return error('Failed: ${err}') }
	return dto.CreatedResp{
		id:  api.id
		msg: 'API created'
	}
}
