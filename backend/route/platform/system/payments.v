module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.pay_api.demo_order { DemoOrder }
import service.pay_api.order { Order }
import service.pay_api.order_extension { OrderExtension }
import service.pay_api.refund { Refund }

// 平台支付订单、退款和异常处理管理入口。
pub fn routes_platform_system_payments(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[Order](mut &Order{}, '/platform/system/payments/orders', mut ctx)
	app.register_routes_platform[OrderExtension](mut &OrderExtension{},
		'/platform/system/payments/order-extensions', mut ctx)
	app.register_routes_platform[Refund](mut &Refund{}, '/platform/system/payments/refunds', mut ctx)
	app.register_routes_platform[DemoOrder](mut &DemoOrder{}, '/platform/system/payments/demo-orders',
		mut ctx)
}

pub fn openapi_tags_platform_system_payments() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.payments'
			summary:     '支付管理'
			description: '平台管理支付订单、退款和异常处理。'
			parent:      'platform.system'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.payments.order'
			summary:     '支付订单'
			parent:      'platform.system.payments'
			controllers: [typeof(Order{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.payments.order_extension'
			summary:     '订单扩展'
			parent:      'platform.system.payments'
			controllers: [typeof(OrderExtension{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.payments.refund'
			summary:     '退款'
			parent:      'platform.system.payments'
			controllers: [typeof(Refund{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.payments.demo_order'
			summary:     '示例订单'
			parent:      'platform.system.payments'
			controllers: [typeof(DemoOrder{}).name.trim_left('&')]
		},
	]
}
