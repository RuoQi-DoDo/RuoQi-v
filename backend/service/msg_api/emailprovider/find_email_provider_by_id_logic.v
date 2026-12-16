module emailprovider

import dto
import veb
import log
import json2 as json
import model.schema_msg { MsgEmailProvider }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '按 ID 查询邮件提供商详情。']
@[veb.OpenApiSummary('按 ID 查询邮件提供商详情')]
@['/find_email_provider_by_id'; post; veb.OpenApi('find_email_provider_by_id_metadata')]
pub fn (app &EmailProvider) find_email_provider_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_email_provider_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &EmailProvider) find_email_provider_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[MsgEmailProvider](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_email_provider_by_id_usecase(mut ctx Context, req dto.IdReq) !MsgEmailProvider {
	find_email_provider_by_id_domain(&req)!
	return find_email_provider_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_email_provider_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('email provider id is required')
	}
}

// ═══ Repository ═══
fn find_email_provider_by_id_repo(mut ctx Context, req dto.IdReq) !MsgEmailProvider {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	providers := sql db {
		select from MsgEmailProvider where id == req.id limit 1
	} or { return error('Failed: ${err}') }

	if providers.len == 0 {
		return error('EmailProvider not found')
	}

	return providers[0]
}
