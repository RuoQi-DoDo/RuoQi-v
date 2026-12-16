module tenant_portal

import model { App }
import veb

pub struct TenantPortal {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TenantPortal) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.tenant.portal'
			summary:     '工作台上下文'
			description: 'Business 访问平面下，当前账号拥有的租户和已加入的租户团队。'
			parent:      'business.tenant'
		},
	]
}
