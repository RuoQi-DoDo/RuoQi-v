module utc

import dto
import veb
import log
import json2 as json
import model.schema_base { BaseUtc }
import common.api
import model { Context }
import time

// ═══ Handler ═══
@[description: '按 ID 更新 UTC 时区偏移资料。']
@[veb.OpenApiSummary('按 ID 更新 UTC 时区偏移资料')]
@['/update'; post; veb.OpenApi('update_utc_metadata')]
pub fn (app &Utc) update_utc_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[UpdateUtcReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := update_utc_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Utc) update_utc_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateUtcReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_utc_usecase(mut ctx Context, req UpdateUtcReq) !dto.MsgResp {
	// Domain 校验
	update_utc_domain(&req)!

	// Repository 更新
	return update_utc_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_utc_domain(req &UpdateUtcReq) ! {
	if req.id == '' {
		return error('currency id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateUtcReq {
	id              string  @[json: 'id'; description: '唯一标识']
	sort            ?int    @[json: 'sort'; description: '排序值，数字越小越靠前']
	name            ?string @[json: 'name'; description: '名称']
	lng_range_start ?f64    @[json: 'lngRangeStart'; description: '经度范围起始值']
	lng_range_end   ?f64    @[json: 'lngRangeEnd'; description: '经度范围结束值']
	lng_mid         ?f64    @[json: 'lngMid'; description: '中心经度']
}

// ═══ Repository ═══
fn update_utc_repo(mut ctx Context, req UpdateUtcReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	// vfmt off
	up_expr := {
		if v := req.sort {
			sort == v
		},
		if v := req.name {
			name == v
		},
		if v := req.lng_range_start {
			lng_range_start == v
		},
		if v := req.lng_range_end {
			lng_range_end == v
		},
		if v := req.lng_mid {
			lng_mid == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on

	sql db {
		dynamic update BaseUtc set up_expr where id == req.id
	} or { return error('Failed to execute SQL query: ${err}') }

	return dto.MsgResp{
		msg: 'UTC updated successfully'
	}
}
