module platform_dictionary

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_platform { PfDictionary }
import common.api
import time

// ═══ Handler ═══
@[description: '更新平台数据字典。']
@[veb.OpenApiSummary('更新平台数据字典')]
@['/update_dictionary'; post; veb.OpenApi('update_dictionary_metadata')]
pub fn (app &PlatformDictionary) update_dictionary_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[UpdateDictionaryReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := update_dictionary_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformDictionary) update_dictionary_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateDictionaryReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_dictionary_usecase(mut ctx Context, req UpdateDictionaryReq) !dto.MsgResp {
	update_dictionary_domain(&req)!
	return update_dictionary_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_dictionary_domain(req &UpdateDictionaryReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateDictionaryReq {
	id          string  @[json: 'id'; description: '唯一标识']
	name        ?string @[json: 'name'; description: '名称']
	code        ?string @[json: 'code'; description: '编码']
	description ?string @[json: 'description'; description: '描述']
	status      ?u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
}

// ═══ Repository ═══
fn update_dictionary_repo(mut ctx Context, req UpdateDictionaryReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	// vfmt off
	up_expr := {
		if v := req.name {
			name == v
		},
		if v := req.code {
			code == v
		},
		if v := req.description {
			description == v
		},
		if v := req.status {
			status == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on
	sql db {
		dynamic update PfDictionary set up_expr where id == req.id
	}!
	return dto.MsgResp{
		msg: 'Dictionary updated'
	}
}
