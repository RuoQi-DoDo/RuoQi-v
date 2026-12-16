module authentication

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.encrypt

// ═══ Handler ═══
@[description: '重置用户密码。']
@[veb.OpenApiSummary('重置用户密码')]
@['/reset_password'; post; veb.OpenApi('reset_password_metadata')]
pub fn (app &Authentication) reset_password_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[ResetPasswordReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := reset_password_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Authentication) reset_password_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[ResetPasswordReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn reset_password_usecase(mut ctx Context, req ResetPasswordReq) !dto.MsgResp {
	reset_password_domain(&req)!
	return reset_password_repo(mut ctx, req)
}

// ═══ Domain ═══
fn reset_password_domain(req &ResetPasswordReq) ! {
	if req.user_id == '' {
		return error('user_id is required')
	}
	if req.old_password == '' {
		return error('old_password is required')
	}
	if req.new_password == '' {
		return error('new_password is required')
	}
}

// ═══ DTO ═══
pub struct ResetPasswordReq {
	user_id      string @[json: 'user_id'; description: '用户 ID']
	old_password string @[json: 'old_password'; description: '原密码']
	new_password string @[json: 'new_password'; description: '新密码']
}

// ═══ Repository ═══
fn reset_password_repo(mut ctx Context, req ResetPasswordReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	user := sql db {
		select from IamUser where id == req.user_id limit 1
	} or { return error('Failed: ${err}') }
	if user.len == 0 {
		return error('user not found')
	}
	if !encrypt.bcrypt_verify(req.old_password, user[0].password) {
		return error('old password is incorrect')
	}
	new_hash := encrypt.bcrypt_hash(req.new_password) or { return error('Failed to hash password') }
	sql db {
		update IamUser set password = new_hash where id == req.user_id
	} or { return error('Failed to update password: ${err}') }
	return dto.MsgResp{
		msg: 'Password updated'
	}
}
