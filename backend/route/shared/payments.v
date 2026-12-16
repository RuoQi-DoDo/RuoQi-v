module shared

import route.runtime { AliasApp, register_routes_shared }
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
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'pay'
		summary:     '支付'
		description: '支付订单、订单扩展、退款和示例订单的共享只读查询。'
	})

	register_routes_shared[OrderRead](mut app, mut &OrderRead{}, '/pay/order', mut ctx)
	register_routes_shared[OrderExtensionRead](mut app, mut &OrderExtensionRead{},
		'/pay/extension', mut ctx)
	register_routes_shared[RefundRead](mut app, mut &RefundRead{}, '/pay/refund', mut ctx)
	register_routes_shared[DemoOrderRead](mut app, mut &DemoOrderRead{}, '/pay/demo', mut ctx)
}
