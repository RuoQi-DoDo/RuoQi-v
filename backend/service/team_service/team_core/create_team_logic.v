module team_core

import dto
import veb
import log
import time
import rand
import json2 as json
import model { Context }
import model.schema_team { TmTeam }
import common.api

// ═══ Handler ═══
@[description: '创建团队。']
@[veb.OpenApiSummary('创建团队')]
@['/create_team'; post; veb.OpenApi('create_team_metadata')]
pub fn (app &TeamCore) create_team_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[CreateTmReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := create_team_usecase(mut ctx, req, 'tenant') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) create_team_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateTmReq](query: false)!
	operation.response[dto.CreatedResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_team_usecase(mut ctx Context, req CreateTmReq, owner_type string) !dto.CreatedResp {
	create_team_domain(&req, owner_type)!
	return create_team_repo(mut ctx, req, owner_type)
}

// ═══ Domain ═══
fn create_team_domain(req &CreateTmReq, owner_type string) ! {
	if req.name == '' {
		return error('name is required')
	}
	validate_team_owner(owner_type, req.tenant_id)!
}

fn validate_team_owner(owner_type string, tenant_id string) ! {
	if owner_type !in ['platform', 'tenant'] {
		return error("owner_type must be 'platform' or 'tenant'")
	}
	if owner_type == 'tenant' && tenant_id == '' {
		return error('tenant_id is required for tenant team')
	}
	if owner_type == 'platform' && tenant_id != '' {
		return error('tenant_id must be empty for platform team')
	}
}

// ═══ DTO ═══
pub struct CreateTmReq {
	tenant_id   string @[json: 'tenantId'; description: '租户 ID']
	name        string @[json: 'name'; description: '名称']
	description string @[json: 'description'; description: '描述']
}

// ═══ Repository ═══
fn create_team_repo(mut ctx Context, req CreateTmReq, owner_type string) !dto.CreatedResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	w := TmTeam{
		id:          rand.uuid_v7()
		owner_type:  owner_type
		tenant_id:   if req.tenant_id == '' { none } else { req.tenant_id }
		name:        req.name
		description: req.description
		status:      1
		created_at:  time.now()
		updated_at:  time.now()
	}
	sql db {
		insert w into TmTeam
	} or { return error('Failed: ${err}') }
	return dto.CreatedResp{
		id:  w.id
		msg: 'Team created'
	}
}
