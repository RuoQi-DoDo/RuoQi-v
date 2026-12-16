module platform_menu

import dto
import veb
import log
import json2 as json
import model { Context }
import model.schema_platform { PfMenu }
import common.api

// ═══ Handler ═══
@[description: '按 ID 查询平台菜单详情。']
@[veb.OpenApiSummary('按 ID 查询平台菜单详情')]
@['/find_menu_by_id'; post; veb.OpenApi('find_menu_by_id_metadata')]
pub fn (app &PlatformMenu) find_menu_by_id_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	req := json.decode[dto.IdReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}
	result := find_menu_by_id_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformMenu) find_menu_by_id_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[dto.IdReq](query: false)!
	operation.response[PfMenu](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_menu_by_id_usecase(mut ctx Context, req dto.IdReq) !PfMenu {
	find_menu_by_id_domain(&req)!
	return find_menu_by_id_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_menu_by_id_domain(req &dto.IdReq) ! {
	if req.id == '' {
		return error('id is required')
	}
}

// ═══ Repository ═══
fn find_menu_by_id_repo(mut ctx Context, req dto.IdReq) !PfMenu {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	menus := sql db {
		select from PfMenu where id == req.id && del_flag == 0 limit 1
	} or { return error('Failed: ${err}') }
	if menus.len == 0 {
		return error('Menu not found')
	}
	return menus[0]
}
