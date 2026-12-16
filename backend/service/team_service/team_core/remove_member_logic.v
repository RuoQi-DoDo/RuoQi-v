module team_core

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_team { TmMember, TmMemberRole }
import common.api

// ═══ Handler ═══
@[description: '移除团队成员。']
@[veb.OpenApiSummary('移除团队成员')]
@['/remove_member'; post; veb.OpenApi('remove_member_metadata')]
pub fn (app &TeamCore) remove_member_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[RemoveMemberReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := remove_member_usecase(mut ctx, req, 'external_account') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) remove_member_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[RemoveMemberReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn remove_member_usecase(mut ctx Context, req RemoveMemberReq, principal_type string) !dto.MsgResp {
	remove_member_domain(&req)!
	return remove_member_repo(mut ctx, req, principal_type)
}

// ═══ Domain ═══
fn remove_member_domain(req &RemoveMemberReq) ! {
	if req.team_id == '' {
		return error('team_id is required')
	}
	if req.user_id == '' {
		return error('user_id is required')
	}
}

// ═══ DTO ═══
pub struct RemoveMemberReq {
	team_id string  @[json: 'teamId'; description: '团队 ID']
	user_id string  @[json: 'userId'; description: '用户 ID']
	role_id ?string @[json: 'roleId'; description: '角色 ID']
}

// ═══ Repository ═══
fn remove_member_repo(mut ctx Context, req RemoveMemberReq, principal_type string) !dto.MsgResp {
	ctx.scope_sc.team_id = req.team_id
	mut db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	if role_id := req.role_id {
		// 仅移除指定角色 — 单条语句，无需事务
		sql db {
				delete from TmMemberRole where team_id == req.team_id && user_id == req.user_id
				&& principal_type == principal_type && role_id == role_id
		}!
		return dto.MsgResp{
			msg: 'Role removed from member'
		}
	}

	// 移除成员所有角色 + 软删除成员实体 — 事务保证原子性
	db.execute('BEGIN') or { return error('Failed to begin transaction: ${err}') }
	sql db {
			delete from TmMemberRole where team_id == req.team_id && user_id == req.user_id
			&& principal_type == principal_type
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to delete member roles: ${err}')
	}
	sql db {
		update TmMember set del_flag = -1, deleted_at = time.now() where
			team_id == req.team_id && user_id == req.user_id && principal_type == principal_type
	} or {
		db.execute('ROLLBACK') or {}
		return error('Failed to remove member: ${err}')
	}
	db.execute('COMMIT') or { return error('Failed to commit transaction: ${err}') }
	return dto.MsgResp{
		msg: 'Member removed'
	}
}
