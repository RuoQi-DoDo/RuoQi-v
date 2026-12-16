module team_core

import veb
import log
import model { Context }
import model.schema_team { TmTeam }
import common.api

// ═══ Handler ═══
@[description: '查询团队列表。']
@[veb.OpenApiSummary('查询团队列表')]
@['/find_team_all'; post; veb.OpenApi('find_team_all_metadata')]
pub fn (app &TeamCore) find_team_all_handler(mut ctx Context) veb.Result {
	result := find_team_all_usecase(mut ctx, 'tenant') or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &TeamCore) find_team_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]TmTeam](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_team_all_usecase(mut ctx Context, owner_type string) ![]TmTeam {
	if owner_type !in ['platform', 'tenant'] {
		return error("owner_type must be 'platform' or 'tenant'")
	}
	return find_team_all_repo(mut ctx, owner_type)
}

// ═══ Repository ═══
fn find_team_all_repo(mut ctx Context, owner_type string) ![]TmTeam {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	return sql db {
		select from TmTeam where owner_type == owner_type && del_flag == 0
	} or { return error('Failed: ${err}') }
}
