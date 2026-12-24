module user

import veb
import log
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '查询用户列表。']
@[veb.OpenApiSummary('查询用户列表')]
@['/find_user_all'; post; veb.OpenApi('find_user_all_metadata')]
pub fn (app &User) find_user_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_user_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) find_user_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]IamUser](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_user_all_usecase(mut ctx Context) ![]IamUser {
	return find_user_all_repo(mut ctx)
}

// ═══ Repository ═══
fn find_user_all_repo(mut ctx Context) ![]IamUser {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	users := sql db {
		select from IamUser where realm == auth_realm.platform && del_flag == 0
	} or { return error('Failed: ${err}') }
	return users
}
