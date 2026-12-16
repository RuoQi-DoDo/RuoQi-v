module tenant_member

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_tenant { TnMember }
import common.api as capi

// ═══ Handler ═══
@[description: '移除租户成员。']
@[veb.OpenApiSummary('移除租户成员')]
@['/remove_member'; post; veb.OpenApi('remove_member_metadata')]
pub fn (app &TenantMember) remove_member_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[RemoveMemberReq](ctx.req.data) or {
		return ctx.json(capi.json_error(code: capi.err_common_param_invalid, msg: err.msg()))
	}
	result := remove_member_usecase(mut ctx, req) or {
		return ctx.json(capi.json_error(
			code: capi.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(capi.json_success(data: result))
}

fn (app &TenantMember) remove_member_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[RemoveMemberReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn remove_member_usecase(mut ctx Context, req RemoveMemberReq) !dto.MsgResp {
	remove_member_domain(&req)!
	return remove_member_repo(mut ctx, req)
}

// ═══ Domain ═══
fn remove_member_domain(req &RemoveMemberReq) ! {
	if req.user_id == '' {
		return error('userId is required')
	}
}

// ═══ DTO ═══
pub struct RemoveMemberReq {
	user_id string @[json: 'userId'; description: '用户 ID']
}

// ═══ Repository ═══
fn remove_member_repo(mut ctx Context, req RemoveMemberReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire scoped DB: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	tenant_id := ctx.svc_iam.active_tenant_id
	product_id := ctx.svc_iam.active_subproduct_id
	portal_id := ctx.svc_iam.active_subportal_id

	// Verify member exists before soft-deleting
	existing := sql db {
		select from TnMember where user_id == req.user_id && tenant_id == tenant_id
		&& product_id == product_id && portal_id == portal_id && del_flag == 0 limit 1
	} or { return error('Failed to query member: ${err}') }
	if existing.len == 0 {
		return error('member not found')
	}

	sql db {
		update TnMember set del_flag = -1, status = 0, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where user_id == req.user_id && tenant_id == tenant_id && product_id == product_id
		&& portal_id == portal_id && del_flag == 0
	} or { return error('Failed to remove member: ${err}') }
	return dto.MsgResp{
		msg: '成员已移除'
	}
}
