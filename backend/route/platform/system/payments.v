module system

import route.runtime { AliasApp, register_routes_platform }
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
	register_platform_system_openapi_groups(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform.system.payments'
		summary:     '支付管理'
		description: '平台管理支付订单、退款和异常处理。'
		parent:      'platform.system'
	})
	register_routes_platform[Order](mut app, mut &Order{}, '/platform/system/payments/orders',
		mut ctx)
	register_routes_platform[OrderExtension](mut app, mut &OrderExtension{},
		'/platform/system/payments/order-extensions', mut ctx)
	register_routes_platform[Refund](mut app, mut &Refund{}, '/platform/system/payments/refunds',
		mut ctx)
	register_routes_platform[DemoOrder](mut app, mut &DemoOrder{},
		'/platform/system/payments/demo-orders', mut ctx)
}
