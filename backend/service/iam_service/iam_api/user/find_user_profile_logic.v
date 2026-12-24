module user

import veb
import log
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '查询当前用户资料。']
@[veb.OpenApiSummary('查询当前用户资料')]
@['/profile'; get; veb.OpenApi('find_user_profile_metadata')]
pub fn (app &User) find_user_profile_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_user_profile_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) find_user_profile_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[UserProfileResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_user_profile_usecase(mut ctx Context) !UserProfileResp {
	find_user_profile_domain(mut ctx)!
	return find_user_profile_repo(mut ctx)
}

// ═══ Domain ═══
fn find_user_profile_domain(mut ctx Context) ! {
	if ctx.svc_iam.user_id == '' {
		return error('user not authenticated')
	}
}

// ═══ DTO ═══
pub struct UserProfileResp {
	user_id     string @[json: 'user_id'; description: '用户 ID']
	username    string @[json: 'username'; description: '用户名']
	nickname    string @[json: 'nickname'; description: '昵称']
	avatar      string @[json: 'avatar'; description: '头像地址']
	email       string @[json: 'email'; description: '邮箱地址']
	mobile      string @[json: 'mobile'; description: '手机号']
	description string @[json: 'description'; description: '描述']
	home_path   string @[json: 'homePath'; description: '默认首页路径']
}

// ═══ Repository ═══
fn find_user_profile_repo(mut ctx Context) !UserProfileResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	user := sql db {
		select from IamUser where id == ctx.svc_iam.user_id && realm == auth_realm.platform
		&& del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if user.len == 0 {
		return error('user not found')
	}
	return UserProfileResp{
		user_id:     user[0].id
		username:    user[0].username
		nickname:    user[0].nickname
		avatar:      user[0].avatar
		email:       user[0].email
		mobile:      user[0].mobile
		description: user[0].description
		home_path:   user[0].home_path
	}
}
