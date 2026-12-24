module user

import dto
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
@[description: '创建用户账号。']
@[veb.OpenApiSummary('创建用户账号')]
@['/create_user'; post; veb.OpenApi('create_user_metadata')]
pub fn (app &User) create_user_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateUserReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_user_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) create_user_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateUserReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_user_usecase(mut ctx Context, req CreateUserReq) !dto.MsgResp {
	create_user_domain(&req)!
	user_id := rand.uuid_v7()
	password_hash := encrypt.bcrypt_hash(req.password) or {
		return error('Failed to hash password')
	}
	create_user_repo(mut ctx, req, user_id, password_hash)!
	return dto.MsgResp{
		msg: 'User created successfully'
	}
}

// ═══ Domain ═══
fn create_user_domain(req &CreateUserReq) ! {
	if req.username == '' || req.password == '' {
		return error('username and password cannot be empty')
	}
	if req.realm != '' && !auth_realm.is_platform(req.realm) {
		return error('platform user realm must be platform')
	}
}

// ═══ DTO ═══
pub struct CreateUserReq {
	realm        string    @[json: 'realm'; description: '账号域：platform 平台运营 / external 外部账号']
	avatar       string    @[json: 'avatar'; description: '头像地址']
	description  string    @[json: 'description'; description: '描述']
	mobile       string    @[json: 'mobile'; description: '手机号']
	email        string    @[json: 'email'; description: '邮箱地址']
	home_path    string    @[json: 'homePath'; description: '默认首页路径']
	nickname     string    @[json: 'nickname'; description: '昵称']
	password     string    @[json: 'password'; description: '密码']
	status       u8        @[json: 'status'; description: '状态：0 禁用，1 启用']
	username     string    @[json: 'username'; description: '用户名']
	position_ids []string  @[json: 'positionIds'; description: '岗位 ID 列表']
	created_at   time.Time @[json: 'createdAt'; description: '创建时间']
	updated_at   time.Time @[json: 'updatedAt'; description: '更新时间']
}

// ═══ Repository ═══
fn create_user_repo(mut ctx Context, req CreateUserReq, user_id string, password_hash string) ! {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	user := IamUser{
		id:          user_id
		realm:       auth_realm.platform
		username:    req.username
		password:    password_hash
		nickname:    req.nickname
		description: req.description
		email:       req.email
		mobile:      req.mobile
		avatar:      req.avatar
		home_path:   req.home_path
		status:      req.status
		created_at:  req.created_at
		updated_at:  req.updated_at
		creator_id:  ctx.svc_iam.user_id
	}
	sql db {
		insert user into IamUser
	}!
}
