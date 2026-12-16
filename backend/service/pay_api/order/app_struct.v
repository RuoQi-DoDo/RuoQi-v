module order

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.payments.order', '支付订单', 'platform.system.payments')]
pub struct Order {
	App
}

pub struct OrderRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &OrderRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'pay.order'
			summary:     '支付订单'
			description: '支付订单生命周期管理。'
			parent:      'pay'
		},
	]
}
