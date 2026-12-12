module shared

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.pay_api.demo_order { DemoOrderRead }
import service.pay_api.order { OrderRead }
import service.pay_api.order_extension { OrderExtensionRead }
import service.pay_api.refund { RefundRead }

// =============================================================================
// 支付运行时只读入口。平台完整管理入口由 platform/system/payments.v 提供。
// =============================================================================

pub fn routes_shared_payments(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	app.register_routes_shared[OrderRead](mut &OrderRead{}, '/pay/order', mut ctx)
	app.register_routes_shared[OrderExtensionRead](mut &OrderExtensionRead{}, '/pay/extension', mut ctx)
	app.register_routes_shared[RefundRead](mut &RefundRead{}, '/pay/refund', mut ctx)
	app.register_routes_shared[DemoOrderRead](mut &DemoOrderRead{}, '/pay/demo', mut ctx)
}

pub fn openapi_tags_shared_payments() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'pay'
			summary:     '支付'
			description: '支付订单、订单扩展、退款和示例订单的共享只读查询。'
		},
		veb.OpenApiTagConfig{
			name:        'pay.order'
			summary:     '支付订单'
			description: '支付订单生命周期管理。'
			parent:      'pay'
			controllers: [typeof(OrderRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'pay.order_extension'
			summary:     '订单扩展'
			description: '支付订单扩展信息。'
			parent:      'pay'
			controllers: [typeof(OrderExtensionRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'pay.refund'
			summary:     '退款'
			description: '支付退款管理。'
			parent:      'pay'
			controllers: [typeof(RefundRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'pay.demo_order'
			summary:     '示例订单'
			description: '支付流程演示订单。'
			parent:      'pay'
			controllers: [typeof(DemoOrderRead{}).name.trim_left('&')]
		},
	]
}
