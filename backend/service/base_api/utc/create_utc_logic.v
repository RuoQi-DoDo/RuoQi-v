module utc

import dto
import veb
import log
import time
import rand
import json2 as json
import model.schema_base { BaseUtc }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '创建 UTC 时区偏移资料。']
@[veb.OpenApiSummary('创建 UTC 时区偏移资料')]
@['/create'; post; veb.OpenApi('create_utc_metadata')]
pub fn (app &Utc) create_utc_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[CreateUtcReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := create_utc_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Utc) create_utc_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateUtcReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_utc_usecase(mut ctx Context, req CreateUtcReq) !dto.MsgResp {
	// create_utc_domain(&req)!
	return create_utc_repo(mut ctx, req)
}

// ═══ Domain ═══
// fn create_utc_domain(req CreateUtcReq) ! {
// if req.path == '' {
// 	return error('path is required')
// }
// if req.method == '' {
// 	return error('method is required')
// }
// if req.service_name == '' {
// 	return error('service_name is required')
// }
// }

// ═══ DTO ═══
pub struct CreateUtcReq {
	id              string @[json: 'id'; description: '唯一标识']
	sort            ?int   @[json: 'sort'; description: '排序值，数字越小越靠前']
	name            string @[json: 'name'; description: '名称']
	lng_range_start f64    @[json: 'lngRangeStart'; description: '经度范围起始值']
	lng_range_end   f64    @[json: 'lngRangeEnd'; description: '经度范围结束值']
	lng_mid         f64    @[json: 'lngMid'; description: '中心经度']
}

// ═══ Repository ═══
fn create_utc_repo(mut ctx Context, req CreateUtcReq) !dto.MsgResp {
	time_now := time.now()
	base_utc := BaseUtc{
		id:              rand.uuid_v7()
		sort:            req.sort
		name:            req.name
		lng_range_start: req.lng_range_start
		lng_range_end:   req.lng_range_end
		lng_mid:         req.lng_mid
		created_at:      time_now
		updated_at:      time_now
	}

	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	sql db {
		insert base_utc into BaseUtc
	} or { return error('Failed to create UTC: ${err}') }

	return dto.MsgResp{
		msg: 'Utc created successfully'
	}
}
