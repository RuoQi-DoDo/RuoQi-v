module user

import veb
import log
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '查询指定用户信息。']
@[veb.OpenApiSummary('查询指定用户信息')]
@['/find_user_info'; post; veb.OpenApi('find_user_info_metadata')]
pub fn (app &User) find_user_info_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_user_info_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) find_user_info_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[IamUser](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_user_info_usecase(mut ctx Context) !IamUser {
	return find_user_info_repo(mut ctx)
}

// ═══ Repository ═══
fn find_user_info_repo(mut ctx Context) !IamUser {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	users := sql db {
		select from IamUser where id == ctx.svc_iam.user_id && realm == auth_realm.platform
		&& del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if users.len == 0 {
		return error('user not found')
	}
	return users[0]
}
