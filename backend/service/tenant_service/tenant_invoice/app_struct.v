module tenant_invoice

import model { App }
import veb

pub struct TenantInvoice {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TenantInvoice) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.tenant.invoice'
			summary:     '账单'
			description: '租户账单查询。'
			parent:      'business.tenant'
		},
	]
}
