module demo_order

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.payments.demo_order', '示例订单', 'platform.system.payments')]
pub struct DemoOrder {
	App
}

pub struct DemoOrderRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &DemoOrderRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'pay.demo_order'
			summary:     '示例订单'
			description: '支付流程演示订单。'
			parent:      'pay'
		},
	]
}
