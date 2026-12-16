module smsprovider

import veb
import log
import time
import model.schema_msg { MsgSmsProvider }
import common.api
import model { Context }
import json2 as json

// ═══ Handler ═══
@[description: '查询短信提供商列表。']
@[veb.OpenApiSummary('查询短信提供商列表')]
@['/all'; get; veb.OpenApi('find_sms_provider_all_metadata')]
pub fn (app &SmsProvider) find_sms_provider_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[SmsProviderListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_sms_provider_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &SmsProvider) find_sms_provider_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[SmsProviderListReq](query: false)!
	operation.response[SmsProviderListResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_sms_provider_all_usecase(mut ctx Context, req SmsProviderListReq) !SmsProviderListResp {
	find_sms_provider_all_domain()
	return find_sms_provider_all_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_sms_provider_all_domain() {
}

// ═══ DTO ═══
pub struct SmsProviderListReq {
	page      int    @[json: 'page'; description: '页码，从 1 开始']
	page_size int    @[json: 'pageSize'; description: '每页记录数']
	name      string @[json: 'name'; description: '名称']
}

pub struct SmsProviderData {
	id         string  @[json: 'id'; description: '唯一标识']
	name       string  @[json: 'name'; description: '短信提供商名称']
	region     string  @[json: 'region'; description: '服务区域']
	is_default u8      @[json: 'isDefault'; description: '是否默认提供商：0 否，1 是']
	updater_id ?string @[json: 'updaterId'; description: '更新者 ID']
	creator_id ?string @[json: 'creatorId'; description: '创建者 ID']
	created_at string  @[json: 'createdAt'; description: '创建时间']
	updated_at string  @[json: 'updatedAt'; description: '更新时间']
	deleted_at string  @[json: 'deletedAt'; description: '删除时间']
}

pub struct SmsProviderListResp {
	total int               @[description: '总记录数']
	data  []SmsProviderData @[description: '响应数据']
}

// ═══ Repository ═══
fn find_sms_provider_all_repo(mut ctx Context, req SmsProviderListReq) !SmsProviderListResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	mut count := sql db {
		select count from MsgSmsProvider
	} or { return error('Failed to execute SQL query: ${err}') }

	offset_num := (req.page - 1) * req.page_size
	// vfmt off
	where_expr := {
		if req.name != '' {name == req.name}
	}
	// vfmt on
	result := sql db {
		dynamic select from MsgSmsProvider where where_expr limit req.page_size offset offset_num
	} or { return error('Failed to execute SQL query: ${err}') }

	mut datalist := []SmsProviderData{}
	for row in result {
		datalist << SmsProviderData{
			id:         row.id
			name:       row.name
			region:     row.region
			is_default: row.is_default
			creator_id: row.creator_id
			updater_id: row.updater_id
			created_at: row.created_at.format_ss()
			updated_at: row.updated_at.format_ss()
			deleted_at: (row.deleted_at or { time.Time{} }).format_ss()
		}
	}

	return SmsProviderListResp{
		total: count
		data:  datalist
	}
}
