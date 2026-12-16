module order_extension

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.payments.order_extension', '订单扩展', 'platform.system.payments')]
pub struct OrderExtension {
	App
}

pub struct OrderExtensionRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &OrderExtensionRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'pay.order_extension'
			summary:     '订单扩展'
			description: '支付订单扩展信息。'
			parent:      'pay'
		},
	]
}
