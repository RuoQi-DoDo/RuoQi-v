module smsprovider

import dto
import veb
import log
import time
import rand
import json2 as json
import model.schema_msg { MsgSmsProvider }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '创建短信提供商。']
@[veb.OpenApiSummary('创建短信提供商')]
@['/create'; post; veb.OpenApi('create_sms_provider_metadata')]
pub fn (app &SmsProvider) create_sms_provider_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[CreateSmsProviderReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := create_sms_provider_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &SmsProvider) create_sms_provider_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateSmsProviderReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_sms_provider_usecase(mut ctx Context, req CreateSmsProviderReq) !dto.MsgResp {
	create_sms_provider_domain(&req)!
	return create_sms_provider_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_sms_provider_domain(req &CreateSmsProviderReq) ! {
	if req.name == '' {
		return error('provider name is required')
	}
	if req.secret_id == '' {
		return error('secret id is required')
	}
	if req.region == '' {
		return error('region is required')
	}
}

// ═══ DTO ═══
pub struct CreateSmsProviderReq {
	name       string @[json: 'name'; description: '名称']
	secret_id  string @[json: 'secretId'; description: '密钥 ID']
	secret_key string @[json: 'secretKey'; description: '密钥 Secret']
	region     string @[json: 'region'; description: '地区']
	is_default u8     @[json: 'isDefault'; description: '是否为默认项']
}

// ═══ Repository ═══
fn create_sms_provider_repo(mut ctx Context, req CreateSmsProviderReq) !dto.MsgResp {
	time_now := time.now()
	provider := MsgSmsProvider{
		id:         rand.uuid_v7()
		name:       req.name
		secret_id:  req.secret_id
		secret_key: req.secret_key
		region:     req.region
		is_default: req.is_default
		creator_id: ctx.svc_iam.user_id
		updater_id: ctx.svc_iam.user_id
		created_at: time_now
		updated_at: time_now
	}

	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	sql db {
		insert provider into MsgSmsProvider
	} or { return error('Failed to create SmsProvider: ${err}') }

	return dto.MsgResp{
		msg: 'SmsProvider created successfully'
	}
}
