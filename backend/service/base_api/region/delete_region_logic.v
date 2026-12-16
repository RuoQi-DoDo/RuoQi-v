module region

import dto
import time
import veb
import log
import json2 as json
import model.schema_base { BaseRegion }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 列表软删除国家或地区。']
@[veb.OpenApiSummary('按 ID 列表软删除国家或地区')]
@['/delete'; post; veb.OpenApi('delete_region_metadata')]
pub fn (app &Region) delete_region_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.DeleteIdsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	// Usecase 执行
	result := delete_region_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Region) delete_region_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.DeleteIdsReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_region_usecase(mut ctx Context, req dto.DeleteIdsReq) !dto.MsgResp {
	// Domain 校验
	delete_region_domain(&req)!

	// Repository 执行删除
	return delete_region_repo(mut ctx, req.ids)
}

// ═══ Domain ═══
fn delete_region_domain(req &dto.DeleteIdsReq) ! {
	if req.ids.len == 0 {
		return error('No Region ids provided')
	}
}

// ═══ Repository ═══
fn delete_region_repo(mut ctx Context, region_ids []string) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	sql db {
		update BaseRegion set del_flag = -1, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where id in region_ids && del_flag == 0
	} or { return error('Failed to soft-delete region: ${err}') }

	return dto.MsgResp{
		msg: '${region_ids} region(s) deleted successfully'
	}
}
