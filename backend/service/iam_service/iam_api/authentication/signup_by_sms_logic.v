module authentication

import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.encrypt
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '使用短信验证码注册。']
@[veb.OpenApiSummary('使用短信验证码注册')]
@['/signup_by_sms'; post; veb.OpenApi('signup_by_sms_metadata')]
pub fn (app &Authentication) signup_by_sms_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[SignupBySmsReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := signup_by_sms_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Authentication) signup_by_sms_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[SignupBySmsReq](query: false)!
	operation.response[SignupBySmsResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn signup_by_sms_usecase(mut ctx Context, req SignupBySmsReq) !SignupBySmsResp {
	signup_by_sms_domain(&req)!
	return signup_by_sms_repo(mut ctx, req)
}

// ═══ Domain ═══
fn signup_by_sms_domain(req &SignupBySmsReq) ! {
	if req.mobile == '' {
		return error('mobile is required')
	}
	if req.password == '' {
		return error('password is required')
	}
	if req.otp_code == '' || req.otp_token == '' {
		return error('OTP is required')
	}
}

// ═══ DTO ═══
pub struct SignupBySmsReq {
	username  string @[json: 'username'; description: '用户名']
	password  string @[json: 'password'; description: '密码']
	nickname  string @[json: 'nickname'; description: '昵称']
	mobile    string @[json: 'mobile'; description: '手机号']
	otp_code  string @[json: 'otpCode'; description: '一次性验证码']
	otp_token string @[json: 'otpToken'; description: '一次性验证码令牌']
}

pub struct SignupBySmsResp {
	user_id string @[json: 'user_id'; description: '用户 ID']
	msg     string @[json: 'msg'; description: '提示消息']
}

// ═══ Repository ═══
fn signup_by_sms_repo(mut ctx Context, req SignupBySmsReq) !SignupBySmsResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	mut verification_service := ctx.verification_service()!
	if !verification_service.verify_otp(req.otp_token, req.otp_code) {
		return error('OTP error')
	}
	dup := sql db {
		select from IamUser where mobile == req.mobile limit 1
	} or { return error('Failed: ${err}') }
	if dup.len > 0 {
		return error('mobile already registered')
	}
	user_id := rand.uuid_v7()
	password_hash := encrypt.bcrypt_hash(req.password) or {
		return error('Failed to hash password')
	}
	user := IamUser{
		id:         user_id
		realm:      auth_realm.external
		username:   req.username
		password:   password_hash
		nickname:   req.nickname
		mobile:     req.mobile
		home_path:  '"/dashboard"'
		status:     1
		created_at: time.now()
		updated_at: time.now()
	}
	sql db {
		insert user into IamUser
	} or { return error('Failed to create user: ${err}') }
	return SignupBySmsResp{
		user_id: user_id
		msg:     'Signup successful'
	}
}
