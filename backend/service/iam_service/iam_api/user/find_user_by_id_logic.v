module user

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '按 ID 查询用户详情。']
@[veb.OpenApiSummary('按 ID 查询用户详情')]
@['/find_user_by_id'; post; veb.OpenApi('find_user_by_id_metadata')]
pub fn (app &User) find_user_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_user_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) find_user_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[IamUser](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_user_by_id_usecase(mut ctx Context, req dto.IdReq) !IamUser {
	find_user_by_id_domain(&req)!
	return find_user_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_user_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('user id is required')
	}
}

// ═══ Repository ═══
fn find_user_by_id_repo(mut ctx Context, req dto.IdReq) !IamUser {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	users := sql db {
		select from IamUser where id == req.id && realm == auth_realm.platform
		&& del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if users.len == 0 {
		return error('user not found')
	}
	return users[0]
}
