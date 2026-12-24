module business

import route.runtime {
	AliasApp,
	register_routes_business_identity,
	register_routes_business_tenant_owner,
}
import log
import veb
import model { Context }
import service.tenant_service.tenant_subproduct { TenantSubProduct }
import service.tenant_service.tenant_member { TenantMember }
import service.tenant_service.tenant_invoice { TenantInvoice }
import service.tenant_service.tenant_config { TenantConfig }
import service.tenant_service.tenant_portal { TenantPortal }

// =============================================================================
// Business 是外部账号访问平面，不是领域实体。
// Tenant 是商户账户和应用所有权边界；Tenant Team 是租户下的协作边界。
// 因此 URL 前缀使用 /business，服务、模型和响应统一使用 Tenant/Team 命名。
//
// tenant owner 中间件：JWT 身份 + tn_tenant.owner_id 校验 + tenant_id datascope 隔离。
// X-Tenant-ID 必填；X-Product-ID / X-Portal-ID 由需要产品门户上下文的手续读取。
// =============================================================================

pub fn routes_business_tenant(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_business_openapi_group(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'business.tenant'
		summary:     '商户租户'
		description: '商户唯一所有者管理产品订阅、成员、账单和配置。'
		parent:      'business'
	})

	// 当前账号可访问的租户和团队上下文
	register_routes_business_identity[TenantPortal](mut app, mut &TenantPortal{}, '/business',
		mut ctx)

	// 产品订阅
	register_routes_business_tenant_owner[TenantSubProduct](mut app, mut &TenantSubProduct{},
		'/business/tenants/subproducts', mut ctx)

	// 成员管理
	register_routes_business_tenant_owner[TenantMember](mut app, mut &TenantMember{},
		'/business/tenants/members', mut ctx)

	// 账单查看
	register_routes_business_tenant_owner[TenantInvoice](mut app, mut &TenantInvoice{},
		'/business/tenants/invoices', mut ctx)
	// 租户配置
	register_routes_business_tenant_owner[TenantConfig](mut app, mut &TenantConfig{},
		'/business/tenants/config', mut ctx)
}
