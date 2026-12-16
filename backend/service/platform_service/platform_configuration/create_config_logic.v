module platform_configuration

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_platform { PfConfig }
import common.api

// ═══ Handler ═══
@[description: '创建平台系统配置。']
@[veb.OpenApiSummary('创建平台系统配置')]
@['/create_config'; post; veb.OpenApi('create_config_metadata')]
pub fn (app &PlatformConfiguration) create_config_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateConfigReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_config_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformConfiguration) create_config_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateConfigReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_config_usecase(mut ctx Context, req CreateConfigReq) !dto.CreatedResp {
	create_config_domain(&req)!
	return create_config_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_config_domain(req &CreateConfigReq) ! {
	if req.key == '' {
		return error('key is required')
	}
}

// ═══ DTO ═══
pub struct CreateConfigReq {
	key         string @[json: 'key'; description: '键']
	value       string @[json: 'value'; description: '值']
	category    string @[json: 'category'; description: '分类']
	description string @[json: 'description'; description: '描述']
}

// ═══ Repository ═══
fn create_config_repo(mut ctx Context, req CreateConfigReq) !dto.CreatedResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	c := PfConfig{
		id:          rand.uuid_v7()
		key:         req.key
		value:       req.value
		category:    req.category
		description: req.description
		status:      1
		created_at:  time.now()
		updated_at:  time.now()
	}
	sql db {
		insert c into PfConfig
	} or { return error('Failed: ${err}') }
	return dto.CreatedResp{
		id:  c.id
		msg: 'Configuration created'
	}
}
