module platform_menu

import veb
import log
import model { Context }
import model.schema_platform { PfMenu }
import common.api

// ═══ Handler ═══
@[description: '查询菜单列表。']
@[veb.OpenApiSummary('查询菜单列表')]
@['/find_menu_all'; post; veb.OpenApi('find_menu_all_metadata')]
pub fn (app &PlatformMenu) find_menu_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_menu_all_usecase(mut ctx) or {
		return ctx.json(api.json_error(code: api.err_common_server, msg: err.msg()))
	}
	return ctx.json(api.json_success(data: result))
}

fn (app &PlatformMenu) find_menu_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]PfMenu](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_menu_all_usecase(mut ctx Context) ![]PfMenu {
	return find_menu_all_repo(mut ctx)
}

// ═══ Repository ═══
fn find_menu_all_repo(mut ctx Context) ![]PfMenu {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }
	menus := sql db {
		select from PfMenu where del_flag == 0 order by order_no
	} or { return error('Failed: ${err}') }
	return menus
}
