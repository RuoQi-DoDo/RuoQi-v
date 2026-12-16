module tenant_member

import model { App }
import veb

pub struct TenantMember {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TenantMember) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.tenant.member'
			summary:     '租户成员'
			description: '租户成员邀请、查询和移除。'
			parent:      'business.tenant'
		},
	]
}
