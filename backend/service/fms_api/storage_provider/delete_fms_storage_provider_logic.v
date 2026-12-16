module storage_provider

import dto
import veb
import time
import log
import json2 as json
import model.schema_fms { FmsStorageProvider }
import common.api
import model { Context }

@[description: '删除存储提供商。']
@[veb.OpenApiSummary('删除存储提供商')]
@['/delete'; post; veb.OpenApi('delete_fms_storage_provider_metadata')]
pub fn (app &StorageProvider) delete_fms_storage_provider_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.DeleteIdsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_fms_storage_provider_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &StorageProvider) delete_fms_storage_provider_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.DeleteIdsReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

pub fn delete_fms_storage_provider_usecase(mut ctx Context, req dto.DeleteIdsReq) !dto.MsgResp {
	delete_fms_storage_provider_domain(&req)!
	return delete_fms_storage_provider_repo(mut ctx, req.ids)
}

fn delete_fms_storage_provider_domain(req &dto.DeleteIdsReq) ! {
	if req.ids.len == 0 {
		return error('No FmsStorageProvider ids provided')
	}
}

fn delete_fms_storage_provider_repo(mut ctx Context, ids []string) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update FmsStorageProvider set del_flag = -1, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where id in ids && del_flag == 0
	} or { return error('Failed to soft-delete storage providers: ${err}') }
	return dto.MsgResp{
		msg: '${ids.len} FmsStorageProvider(s) deleted successfully'
	}
}
