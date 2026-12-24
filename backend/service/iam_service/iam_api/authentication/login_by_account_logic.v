module authentication

import veb
import log
import time
import rand
import json2 as json
import model { Context }
import service.iam_service.iam_api.iam_token
import model.schema_iam { IamToken, IamUser }
import common.api
import common.encrypt
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '使用账号密码登录。']
@[veb.OpenApiSummary('使用账号密码登录')]
@['/login_by_account'; post; veb.OpenApi('login_by_account_metadata')]
pub fn (app &Authentication) login_by_account_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[LoginByAccountReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := login_by_account_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Authentication) login_by_account_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[LoginByAccountReq](query: false)!
	operation.response[LoginByAccountResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn login_by_account_usecase(mut ctx Context, req LoginByAccountReq) !LoginByAccountResp {
	login_by_account_domain(&req)!
	return login_by_account_repo(mut ctx, req)
}

// ═══ Domain ═══
fn login_by_account_domain(req &LoginByAccountReq) ! {
	if req.username == '' {
		return error('username is required')
	}
	if req.password == '' {
		return error('password is required')
	}
	if req.captcha_id == '' || req.captcha_text == '' {
		return error('captcha error')
	}
}

// ═══ DTO ═══
pub struct LoginByAccountReq {
	username     string  @[json: 'username'; description: '用户名']
	password     string  @[json: 'password'; description: '密码']
	captcha_text string  @[json: 'captcha_text'; description: '验证码内容']
	captcha_id   string  @[json: 'captcha_id'; description: '验证码 ID']
	status       u8      @[json: 'status'; description: '状态：0 禁用，1 启用']
	source       string  @[json: 'source'; description: '来源']
	login_ip     ?string @[json: 'login_ip'; description: '登录 IP 地址']
	device_id    ?string @[json: 'device_id'; description: '设备 ID']
}

pub struct LoginByAccountResp {
	expired_at string @[json: 'expired_at'; description: '过期时间']
	user_id    string @[json: 'user_id'; description: '用户 ID']
	token_jwt  string @[json: 'token_jwt'; description: 'JWT 令牌']
}

// ═══ Repository ═══
fn login_by_account_repo(mut ctx Context, req LoginByAccountReq) !LoginByAccountResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	mut verification_service := ctx.verification_service()!
	if !verification_service.verify_captcha(req.captcha_id, req.captcha_text) {
		return error('Captcha error')
	}
	user_info := sql db {
		select from IamUser where username == req.username && del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if user_info.len == 0 {
		return error('UserName not exist')
	}
	if !encrypt.bcrypt_verify(req.password, user_info[0].password) {
		return error('UserName or Password error')
	}
	user_realm := auth_realm.normalize(user_info[0].realm)
	if !auth_realm.is_valid(user_realm) {
		return error('account realm is invalid')
	}
	expired_at := time.now().add_days(30)
	token_jwt := iam_token.generate_iam_token(mut ctx, user_info[0].id, req.username, req.login_ip or {
		''
	}, req.device_id or { '' }, user_realm) or { return error('Failed to generate token') }
	t := IamToken{
		id:         rand.uuid_v7()
		status:     req.status
		user_id:    user_info[0].id
		username:   req.username
		token:      token_jwt
		source:     req.source
		expired_at: expired_at
		created_at: time.now()
		updated_at: time.now()
	}
	sql db {
		upsert t into IamToken
	} or { return error('Failed: ${err}') }
	return LoginByAccountResp{
		expired_at: expired_at.str()
		user_id:    user_info[0].id
		token_jwt:  t.token
	}
}
