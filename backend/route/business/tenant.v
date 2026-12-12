module business

import route.runtime { AliasApp }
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

	// 当前账号可访问的租户和团队上下文
	app.register_routes_authenticated[TenantPortal](mut &TenantPortal{}, '/business', 'business',
		mut ctx)

	// 产品订阅
	app.register_routes_business_tenant_owner[TenantSubProduct](mut &TenantSubProduct{},
		'/business/tenants/subproducts', mut ctx)

	// 成员管理
	app.register_routes_business_tenant_owner[TenantMember](mut &TenantMember{}, '/business/tenants/members',
		mut ctx)

	// 账单查看
	app.register_routes_business_tenant_owner[TenantInvoice](mut &TenantInvoice{},
		'/business/tenants/invoices', mut ctx)

	// 租户配置
	app.register_routes_business_tenant_owner[TenantConfig](mut &TenantConfig{}, '/business/tenants/config',
		mut ctx)
}

pub fn openapi_tags_business_tenant() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business'
			summary:     '商户工作台'
			description: '外部账号访问自己拥有或加入的商户、团队和应用。'
		},
		veb.OpenApiTagConfig{
			name:        'business.tenant'
			summary:     '商户账户'
			description: '商户唯一所有者管理产品订阅、成员、账单和配置。'
			parent:      'business'
		},
		veb.OpenApiTagConfig{
			name:        'business.tenant.portal'
			summary:     '工作台上下文'
			description: 'Business 访问平面下，当前账号拥有的租户和已加入的租户团队。'
			parent:      'business.tenant'
			controllers: [typeof(TenantPortal{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'business.tenant.subproduct'
			summary:     '产品订阅'
			description: '租户产品及套餐订阅。'
			parent:      'business.tenant'
			controllers: [typeof(TenantSubProduct{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'business.tenant.member'
			summary:     '租户成员'
			description: '租户成员邀请、查询和移除。'
			parent:      'business.tenant'
			controllers: [typeof(TenantMember{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'business.tenant.invoice'
			summary:     '账单'
			description: '租户账单查询。'
			parent:      'business.tenant'
			controllers: [typeof(TenantInvoice{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'business.tenant.config'
			summary:     '租户配置'
			description: '租户产品运行配置。'
			parent:      'business.tenant'
			controllers: [typeof(TenantConfig{}).name.trim_left('&')]
		},
	]
}
