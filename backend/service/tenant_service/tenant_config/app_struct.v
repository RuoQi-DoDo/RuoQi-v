module tenant_config

import model { App }
import veb

pub struct TenantConfig {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TenantConfig) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.tenant.config'
			summary:     '租户配置'
			description: '租户产品运行配置。'
			parent:      'business.tenant'
		},
	]
}
