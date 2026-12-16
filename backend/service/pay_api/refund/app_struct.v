module refund

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.payments.refund', '退款', 'platform.system.payments')]
pub struct Refund {
	App
}

pub struct RefundRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &RefundRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'pay.refund'
			summary:     '退款'
			description: '支付退款管理。'
			parent:      'pay'
		},
	]
}
