module profile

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
@[description: '更新个人资料。']
@[veb.OpenApiSummary('更新个人资料')]
@['/update_profile'; post; veb.OpenApi('update_profile_metadata')]
pub fn (app &Profile) update_profile_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[UpdateProfileReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := update_profile_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &Profile) update_profile_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateProfileReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_profile_usecase(mut ctx Context, req UpdateProfileReq) !dto.MsgResp {
	update_profile_domain(mut ctx)!
	update_profile_repo(mut ctx, req)!
	return dto.MsgResp{
		msg: 'Profile updated successfully'
	}
}

// ═══ Domain ═══
fn update_profile_domain(mut ctx Context) ! {
	if ctx.svc_iam.user_id == '' {
		return error('user not authenticated')
	}
}

// ═══ DTO ═══
pub struct UpdateProfileReq {
	nickname    string @[json: 'nickname'; description: '昵称']
	email       string @[json: 'email'; description: '邮箱地址']
	mobile      string @[json: 'mobile'; description: '手机号']
	avatar      string @[json: 'avatar'; description: '头像地址']
	description string @[json: 'description'; description: '描述']
}

// ═══ Repository ═══
fn update_profile_repo(mut ctx Context, req UpdateProfileReq) ! {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	user_realm := auth_realm.normalize(ctx.svc_iam.active_realm)
	sql db {
		update IamUser set nickname = req.nickname, email = req.email, mobile = req.mobile,
		avatar = req.avatar, description = req.description, updated_at = time.now()
		where id == ctx.svc_iam.user_id && realm == user_realm
	}!
}
