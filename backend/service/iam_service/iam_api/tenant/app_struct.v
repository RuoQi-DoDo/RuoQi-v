module tenant

import model { App }
import veb

pub struct Tenant {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Tenant) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'iam.tenant_access'
			summary:     '租户入口'
			description: '当前登录用户可访问的租户。'
			parent:      'iam'
		},
	]
}
