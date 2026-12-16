module smsprovider

import dto
import veb
import log
import time
import json2 as json
import model.schema_msg { MsgSmsProvider }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '更新短信提供商。']
@[veb.OpenApiSummary('更新短信提供商')]
@['/update'; post; veb.OpenApi('update_sms_provider_metadata')]
pub fn (app &SmsProvider) update_sms_provider_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[UpdateSmsProviderReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := update_sms_provider_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &SmsProvider) update_sms_provider_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateSmsProviderReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_sms_provider_usecase(mut ctx Context, req UpdateSmsProviderReq) !dto.MsgResp {
	update_sms_provider_domain(&req)!
	return update_sms_provider_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_sms_provider_domain(req &UpdateSmsProviderReq) ! {
	if req.id == '' {
		return error('sms provider id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateSmsProviderReq {
	id         string  @[json: 'id'; description: '唯一标识']
	name       ?string @[json: 'name'; description: '名称']
	secret_id  ?string @[json: 'secretId'; description: '密钥 ID']
	secret_key ?string @[json: 'secretKey'; description: '密钥 Secret']
	region     ?string @[json: 'region'; description: '地区']
	is_default ?u8     @[json: 'isDefault'; description: '是否为默认项']
}

// ═══ Repository ═══
fn update_sms_provider_repo(mut ctx Context, req UpdateSmsProviderReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	// vfmt off
	up_expr := {
		if v := req.name {
			name == v
		},
		if v := req.secret_id {
			secret_id == v
		},
		if v := req.secret_key {
			secret_key == v
		},
		if v := req.region {
			region == v
		},
		if v := req.is_default {
			is_default == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on

	sql db {
		dynamic update MsgSmsProvider set up_expr where id == req.id
	} or { return error('Failed to execute SQL query: ${err}') }

	return dto.MsgResp{
		msg: 'SmsProvider updated successfully'
	}
}
