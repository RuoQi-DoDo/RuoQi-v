module team_core

import dto
import veb
import log
import time
import json2 as json
import model { Context }
import model.schema_team { TmTeam }
import common.api

// ═══ Handler ═══
@[description: '更新团队。']
@[veb.OpenApiSummary('更新团队')]
@['/update_team'; post; veb.OpenApi('update_team_metadata')]
pub fn (app &TeamCore) update_team_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[UpdateTmReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := update_team_usecase(mut ctx, req, 'tenant') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) update_team_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateTmReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_team_usecase(mut ctx Context, req UpdateTmReq, owner_type string) !dto.MsgResp {
	update_team_domain(&req)!
	return update_team_repo(mut ctx, req, owner_type)
}

// ═══ Domain ═══
fn update_team_domain(req &UpdateTmReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateTmReq {
	id          string  @[json: 'id'; description: '唯一标识']
	name        ?string @[json: 'name'; description: '名称']
	description ?string @[json: 'description'; description: '描述']
	status      ?u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
}

// ═══ Repository ═══
fn update_team_repo(mut ctx Context, req UpdateTmReq, owner_type string) !dto.MsgResp {
	ctx.scope_sc.team_id = req.id
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	// vfmt off
	up_expr := {
		if v := req.name {
			name == v
		},
		if v := req.description {
			description == v
		},
		if v := req.status {
			status == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on
	sql db {
		dynamic update TmTeam set up_expr where id == req.id && owner_type == owner_type
		&& del_flag == 0
	} or { return error('Failed to update team: ${err}') }
	return dto.MsgResp{
		msg: 'Team updated'
	}
}
