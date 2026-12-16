module platform_team

import veb
import log
import model { Context }
import common.api
import service.team_service.team_core { find_team_all_usecase }
import model.schema_team { TmTeam }

@[description: '查询平台团队列表。']
@[veb.OpenApiSummary('查询平台团队列表')]
@['/find_team_all'; post; veb.OpenApi('find_team_all_metadata')]
pub fn (app &PlatformTeam) find_team_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_team_all_usecase(mut ctx, 'platform') or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformTeam) find_team_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]TmTeam](envelope: 'data')!
}
