module team_core

import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_team { TmMember, TmMemberRole }
import common.api

// ═══ Handler ═══
@[description: '添加团队成员。']
@[veb.OpenApiSummary('添加团队成员')]
@['/add_member'; post; veb.OpenApi('add_member_metadata')]
pub fn (app &TeamCore) add_member_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[AddMemberReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := add_member_usecase(mut ctx, req, 'external_account') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) add_member_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[AddMemberReq](query: false)!
	operation.response[AddMemberResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn add_member_usecase(mut ctx Context, req AddMemberReq, principal_type string) !AddMemberResp {
	add_member_domain(&req, principal_type)!
	return add_member_repo(mut ctx, req, principal_type)
}

// ═══ Domain ═══
fn add_member_domain(req &AddMemberReq, principal_type string) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
	if req.user_id == '' {
		return error('user_id is required')
	}
	if req.role_id == '' {
		return error('role_id is required')
	}
	if principal_type !in ['platform_operator', 'external_account'] {
		return error('invalid principal_type')
	}
}

// ═══ DTO ═══
pub struct AddMemberReq {
	team_id string @[json: 'teamId'; description: '团队 ID']
	user_id string @[json: 'userId'; description: '用户 ID']
	role_id string @[json: 'roleId'; description: '角色 ID']
}

pub struct AddMemberResp {
	user_id string @[json: 'userId'; description: '用户 ID']
	msg     string @[json: 'msg'; description: '提示消息']
}

// ═══ Repository ═══
fn add_member_repo(mut ctx Context, req AddMemberReq, principal_type string) !AddMemberResp {
	ctx.scope_sc.team_id = req.team_id
	mut db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	// 事务保证成员实体与角色分配的一致性
	db.execute('BEGIN') or { return error('Failed to begin transaction: ${err}') }

	// 1. 维护成员实体记录（一行一个成员）
	m := TmMember{
		team_id:        req.team_id
		principal_type: principal_type
		user_id:        req.user_id
		joined_at:      time.now()
		status:         1
		created_at:     time.now()
		updated_at:     time.now()
	}
	sql db {
		upsert m into TmMember
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to upsert member: ${err}')
	}

	// 2. 分配角色（一行一个角色分配）
	mr := TmMemberRole{
		team_id:        req.team_id
		principal_type: principal_type
		user_id:        req.user_id
		role_id:        req.role_id
	}
	sql db {
		upsert mr into TmMemberRole
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to upsert member role: ${err}')
	}

	db.execute('COMMIT') or { return error('Failed to commit transaction: ${err}') }
	return AddMemberResp{
		user_id: req.user_id
		msg:     'Member added'
	}
}
