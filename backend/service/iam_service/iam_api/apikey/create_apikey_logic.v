module apikey

import veb
import log
import time
import rand
import crypto.rand as crand
import json2 as json
import model { Context }
import model.schema_iam { IamApiKey }
import common.api
import common.auth.api_token

pub struct CreateApiKeyReq {
	name           string   @[json: 'name'; description: '名称']
	tenant_ids     []string @[json: 'tenant_ids'; description: '租户 ID 列表']
	subproduct_ids []string @[json: 'subproduct_ids'; description: '子产品 ID 列表']
	subportal_ids  []string @[json: 'subportal_ids'; description: '子门户 ID 列表']
	scopes         []string @[json: 'scopes'; description: '权限范围列表']
	expired_at     ?string  @[json: 'expired_at'; description: '过期时间']
}

pub struct CreateApiKeyResp {
	id             string   @[json: 'id'; description: '唯一标识']
	name           string   @[json: 'name'; description: '名称']
	plain_sk       string   @[json: 'plain_sk'; description: '明文 Secret Key，仅在创建时返回']
	access_key_id  string   @[json: 'access_key_id'; description: 'Access Key ID']
	key_prefix     string   @[json: 'key_prefix'; description: 'Access Key 前缀']
	key_last_four  string   @[json: 'key_last_four'; description: 'Secret Key 后四位']
	tenant_ids     []string @[json: 'tenant_ids'; description: '租户 ID 列表']
	subproduct_ids []string @[json: 'subproduct_ids'; description: '子产品 ID 列表']
	subportal_ids  []string @[json: 'subportal_ids'; description: '子门户 ID 列表']
	scopes         []string @[json: 'scopes'; description: '权限范围列表']
	expired_at     ?string  @[json: 'expired_at'; description: '过期时间']
	created_at     string   @[json: 'created_at'; description: '创建时间']
}

@[description: '创建 API Key。']
@[veb.OpenApiSummary('创建 API Key')]
@['/create'; post; veb.OpenApi('create_apikey_metadata')]
pub fn (app &ApiKey) create_apikey_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateApiKeyReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_apikey_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: &result))
}

fn (app &ApiKey) create_apikey_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateApiKeyReq](query: false)!
	operation.response[CreateApiKeyResp](envelope: 'data')!
}

fn create_apikey_usecase(mut ctx Context, req CreateApiKeyReq) !CreateApiKeyResp {
	if req.name.len == 0 {
		return error('name is required')
	}
	if req.name.len > 255 {
		return error('name too long, max 255')
	}

	ak_bytes := crand.bytes(16)!
	sk_bytes := crand.bytes(32)!
	ak := 'ak-${ak_bytes.hex()}'
	sk := 'sk-${sk_bytes.hex()}'

	aksk_encrypt := ctx.config.crypt.effective_aksk_encrypt()
	sk_cipher := api_token.encrypt_secret(sk, aksk_encrypt) or {
		return error('Failed to encrypt SK: ${err}')
	}

	tenant_ids_json := json.encode(req.tenant_ids)
	subproduct_ids_json := json.encode(req.subproduct_ids)
	subportal_ids_json := json.encode(req.subportal_ids)
	scopes := if req.scopes.len > 0 { req.scopes } else { ['all'] }
	scopes_json := json.encode(scopes)

	mut expired_at := ?time.Time(none)
	if exp_str := req.expired_at {
		expired_at = time.parse_iso8601(exp_str) or { time.now() }
	}

	id := rand.uuid_v4()
	now := time.now()

	rec := IamApiKey{
		id:                id
		user_id:           ctx.svc_iam.user_id
		name:              req.name
		access_key_id:     ak
		key_prefix:        ak[..10]
		key_last_four:     sk[sk.len - 4..]
		secret_key_cipher: sk_cipher
		tenant_ids:        tenant_ids_json
		subproduct_ids:    subproduct_ids_json
		subportal_ids:     subportal_ids_json
		scopes:            scopes_json
		status:            1
		expired_at:        expired_at
		creator_id:        ctx.svc_iam.user_id
		created_at:        now
		updater_id:        ctx.svc_iam.user_id
		updated_at:        now
	}

	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		insert rec into IamApiKey
	}!

	return CreateApiKeyResp{
		id:             id
		name:           req.name
		plain_sk:       sk
		access_key_id:  ak
		key_prefix:     ak[..10]
		key_last_four:  sk[sk.len - 4..]
		tenant_ids:     req.tenant_ids
		subproduct_ids: req.subproduct_ids
		subportal_ids:  req.subportal_ids
		scopes:         if req.scopes.len > 0 { req.scopes } else { ['all'] }
		expired_at:     req.expired_at
		created_at:     now.format_ss()
	}
}
