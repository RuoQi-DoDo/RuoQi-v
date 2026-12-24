module user

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_iam { IamUser }
import common.api
import common.auth.realm as auth_realm

// ═══ Handler ═══
@[description: '删除用户账号。']
@[veb.OpenApiSummary('删除用户账号')]
@['/delete_user'; post; veb.OpenApi('delete_user_metadata')]
pub fn (app &User) delete_user_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := delete_user_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &User) delete_user_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn delete_user_usecase(mut ctx Context, req dto.IdReq) !dto.MsgResp {
	delete_user_domain(&req)!
	delete_user_repo(mut ctx, req) or { return error('Failed to delete user: ${err}') }
	return dto.MsgResp{
		msg: 'User deleted'
	}
}

// ═══ Domain ═══
fn delete_user_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn delete_user_repo(mut ctx Context, req dto.IdReq) ! {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	sql db {
		update IamUser set del_flag = -1, updated_at = time.now(), updater_id = ctx.svc_iam.user_id
		where id == req.id && realm == auth_realm.platform && del_flag == 0
	} or { return error('Failed to delete user: ${err}') }
}
