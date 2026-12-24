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
@[description: '使用账号密码注册。']
@[veb.OpenApiSummary('使用账号密码注册')]
@['/signup_by_account'; post; veb.OpenApi('signup_by_account_metadata')]
pub fn (app &Authentication) signup_by_account_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[SignupByAccountReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := signup_by_account_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Authentication) signup_by_account_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[SignupByAccountReq](query: false)!
	operation.response[SignupByAccountResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn signup_by_account_usecase(mut ctx Context, req SignupByAccountReq) !SignupByAccountResp {
	signup_by_account_domain(&req)!
	return signup_by_account_repo(mut ctx, req)
}

// ═══ Domain ═══
fn signup_by_account_domain(req &SignupByAccountReq) ! {
	if req.username == '' {
		return error('username is required')
	}
	if req.password == '' {
		return error('password is required')
	}
	if req.password.len < 8 {
		return error('password must be at least 8 characters')
	}
	if req.mobile != '' && !req.mobile.bytes().all(it.is_digit()) {
		return error('mobile must contain only digits')
	}
	if req.captcha_id == '' || req.captcha_text == '' {
		return error('captcha is required')
	}
}

// ═══ DTO ═══
pub struct SignupByAccountReq {
	username     string @[json: 'username'; description: '用户名']
	password     string @[json: 'password'; description: '密码']
	nickname     string @[json: 'nickname'; description: '昵称']
	email        string @[json: 'email'; description: '邮箱地址']
	mobile       string @[json: 'mobile'; description: '手机号']
	captcha_text string @[json: 'captcha_text'; description: '验证码内容']
	captcha_id   string @[json: 'captcha_id'; description: '验证码 ID']
}

pub struct SignupByAccountResp {
	user_id string @[json: 'user_id'; description: '用户 ID']
	msg     string @[json: 'msg'; description: '提示消息']
}

// ═══ Repository ═══
fn signup_by_account_repo(mut ctx Context, req SignupByAccountReq) !SignupByAccountResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	mut verification_service := ctx.verification_service()!
	if !verification_service.verify_captcha(req.captcha_id, req.captcha_text) {
		return error('Captcha error')
	}
	dup := sql db {
		select from IamUser where username == req.username limit 1
	} or { return error('Failed: ${err}') }
	if dup.len > 0 {
		return error('username already exists')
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
		email:      req.email
		mobile:     req.mobile
		home_path:  '"/dashboard"'
		status:     1
		created_at: time.now()
		updated_at: time.now()
	}
	sql db {
		insert user into IamUser
	} or { return error('Failed to create user: ${err}') }
	return SignupByAccountResp{
		user_id: user_id
		msg:     'Signup successful'
	}
}
