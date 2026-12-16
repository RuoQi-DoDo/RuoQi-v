module emailprovider

import dto
import time
import veb
import log
import json2 as json
import model.schema_msg { MsgEmailProvider }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '删除邮件提供商。']
@[veb.OpenApiSummary('删除邮件提供商')]
@['/delete'; post; veb.OpenApi('delete_email_provider_metadata')]
pub fn (app &EmailProvider) delete_email_provider_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.DeleteIdsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := delete_email_provider_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &EmailProvider) delete_email_provider_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.DeleteIdsReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_email_provider_usecase(mut ctx Context, req dto.DeleteIdsReq) !dto.MsgResp {
	delete_email_provider_domain(&req)!
	return delete_email_provider_repo(mut ctx, req.ids)
}

// ═══ Domain ═══
fn delete_email_provider_domain(req &dto.DeleteIdsReq) ! {
	if req.ids.len == 0 {
		return error('No EmailProvider ids provided')
	}
}

// ═══ Repository ═══
fn delete_email_provider_repo(mut ctx Context, ids []string) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	sql db {
		update MsgEmailProvider set del_flag = -1, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where id in ids && del_flag == 0
	} or { return error('Failed to soft-delete email provider: ${err}') }

	return dto.MsgResp{
		msg: '${ids.len} EmailProvider(s) deleted successfully'
	}
}
