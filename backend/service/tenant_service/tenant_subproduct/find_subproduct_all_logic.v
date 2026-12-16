module tenant_subproduct

import veb
import log
import model { Context }
import model.schema_tenant { TnSubProduct }
import common.api as capi

// ═══ Handler ═══
@[description: '查询租户产品订阅列表。']
@[veb.OpenApiSummary('查询租户产品订阅列表')]
@['/find_subproduct_all'; get; veb.OpenApi('find_subproduct_all_metadata')]
pub fn (app &TenantSubProduct) find_subproduct_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	result := find_subproduct_all_usecase(mut ctx) or {
		return ctx.json(capi.json_error(
			code: capi.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(capi.json_success(data: result))
}

fn (app &TenantSubProduct) find_subproduct_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[[]TnSubProduct](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_subproduct_all_usecase(mut ctx Context) ![]TnSubProduct {
	return find_subproduct_all_repo(mut ctx)
}

// ═══ Repository ═══
fn find_subproduct_all_repo(mut ctx Context) ![]TnSubProduct {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire scoped DB: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	items := sql db {
		select from TnSubProduct where del_flag == 0
	} or { return error('Failed to query subproducts: ${err}') }
	return items
}
