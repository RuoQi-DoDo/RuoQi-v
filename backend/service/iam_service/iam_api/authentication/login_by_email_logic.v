module authentication

import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_iam { IamToken, IamUser }
import common.api
import common.auth.realm as auth_realm
import service.iam_service.iam_api.iam_token

// ═══ Handler ═══
@[description: '使用邮箱验证码登录。']
@[veb.OpenApiSummary('使用邮箱验证码登录')]
@['/login_by_email'; post; veb.OpenApi('login_by_email_metadata')]
pub fn (app &Authentication) login_by_email_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[LoginByEmailReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := login_by_email_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Authentication) login_by_email_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[LoginByEmailReq](query: false)!
	operation.response[LoginByEmailResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn login_by_email_usecase(mut ctx Context, req LoginByEmailReq) !LoginByEmailResp {
	login_by_email_domain(&req)!
	return login_by_email_repo(mut ctx, req)
}

// ═══ Domain ═══
fn login_by_email_domain(req &LoginByEmailReq) ! {
	if req.email == '' {
		return error('email is required')
	}
	if !req.email.contains('@') {
		return error('invalid email format')
	}
	if req.otp_code == '' || req.otp_token == '' {
		return error('OTP is required')
	}
}

// ═══ DTO ═══
pub struct LoginByEmailReq {
	status    u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
	email     string @[json: 'email'; description: '邮箱地址']
	otp_code  string @[json: 'otpCode'; description: '一次性验证码']
	otp_token string @[json: 'otpToken'; description: '一次性验证码令牌']
	source    string @[json: 'source'; description: '来源']
	login_ip  string @[json: 'loginIp'; description: '登录 IP 地址']
	device_id string @[json: 'deviceId'; description: '设备 ID']
}

pub struct LoginByEmailResp {
	expired_at string @[json: 'expire'; description: '过期时间']
	user_id    string @[json: 'userId'; description: '用户 ID']
	token_jwt  string @[json: 'tokenJwt'; description: 'JWT 令牌']
}

// ═══ Repository ═══
fn login_by_email_repo(mut ctx Context, req LoginByEmailReq) !LoginByEmailResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	mut verification_service := ctx.verification_service()!
	if !verification_service.verify_otp(req.otp_token, req.otp_code) {
		return error('OTP error')
	}
	user_info := sql db {
		select id, username, email, status, realm from IamUser where email == req.email && del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if user_info.len == 0 {
		return error('email not exist')
	}
	user_realm := auth_realm.normalize(user_info[0].realm)
	if !auth_realm.is_valid(user_realm) {
		return error('account realm is invalid')
	}
	expired_at := time.now().add_days(30)
	token_jwt := iam_token.generate_iam_token(mut ctx, user_info[0].id, user_info[0].username, req.login_ip, req.device_id, user_realm) or { return error('Failed to generate token') }
	t := IamToken{
		id:         rand.uuid_v7()
		status:     req.status
		user_id:    user_info[0].id
		username:   user_info[0].username
		token:      token_jwt
		source:     req.source
		expired_at: expired_at
		created_at: time.now()
		updated_at: time.now()
	}
	sql db {
		upsert t into IamToken
	} or { return error('Failed: ${err}') }
	return LoginByEmailResp{
		expired_at: expired_at.str()
		user_id:    user_info[0].id
		token_jwt:  t.token
	}
}
