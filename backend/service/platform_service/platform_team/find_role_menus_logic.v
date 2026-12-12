module platform_team

import veb
import log
import json2 as json
import model { Context }
import common.api
import service.team_service.team_core { FindRolePermReq, find_role_menus_usecase }

@[description: '查询平台团队角色已分配的菜单。']
@['/find_role_menus'; post]
pub fn (app &PlatformTeam) find_role_menus_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[FindRolePermReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_role_menus_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: '${err}'))
	}
	return ctx.json(api.json_success(data: result))
}
