module tenant_subproduct

import model { App }
import veb

pub struct TenantSubProduct {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TenantSubProduct) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.tenant.subproduct'
			summary:     '产品订阅'
			description: '租户产品及套餐订阅。'
			parent:      'business.tenant'
		},
	]
}
