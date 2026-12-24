module user

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.encrypt
import common.auth.realm as auth_realm
import time

// ═══ Handler ═══
@[description: '更新用户账号。']
@[veb.OpenApiSummary('更新用户账号')]
@['/update_user'; post; veb.OpenApi('update_user_metadata')]
pub fn (app &User) update_user_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[UpdateUserReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := update_user_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) update_user_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateUserReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_user_usecase(mut ctx Context, req UpdateUserReq) !dto.MsgResp {
	update_user_domain(&req)!
	password_hash := if pwd := req.password {
		encrypt.bcrypt_hash(pwd) or { return error('Failed to hash password') }
	} else {
		''
	}
	update_user_repo(mut ctx, req, password_hash)!
	return dto.MsgResp{
		msg: 'User updated'
	}
}

// ═══ Domain ═══
fn update_user_domain(req &UpdateUserReq) ! {
	if req.user_id == '' {
		return error('user_id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateUserReq {
	user_id     string  @[json: 'id'; description: '用户 ID']
	avatar      ?string @[json: 'avatar'; description: '头像地址']
	description ?string @[json: 'description'; description: '描述']
	email       ?string @[json: 'email'; description: '邮箱地址']
	home_path   ?string @[json: 'homePath'; description: '默认首页路径']
	mobile      ?string @[json: 'mobile'; description: '手机号']
	nickname    ?string @[json: 'nickname'; description: '昵称']
	password    ?string @[json: 'password'; description: '密码']
	status      ?u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
	username    ?string @[json: 'username'; description: '用户名']
}

// ═══ Repository ═══
fn update_user_repo(mut ctx Context, req UpdateUserReq, password_hash string) ! {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	// vfmt off
	up_expr := {
		if v := req.avatar {
			avatar == v
		},
		if v := req.description {
			description == v
		},
		if v := req.email {
			email == v
		},
		if v := req.home_path {
			home_path == v
		},
		if v := req.mobile {
			mobile == v
		},
		if v := req.nickname {
			nickname == v
		},
		if password_hash != '' {
			password == password_hash
		},
		if v := req.status {
			status == v
		},
		if v := req.username {
			username == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on
	sql db {
		dynamic update IamUser set up_expr where id == req.user_id && realm == auth_realm.platform
	}!
}
