module shared

import route.runtime { AliasApp, register_routes_shared }
import log
import veb
import model { Context }
import service.msg_api.messagesender { MessageSender }

// =============================================================================
// 消息运行时发送入口。
// =============================================================================

pub fn routes_shared_messaging(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'msg'
		summary:     '消息中心'
		description: '跨工作台的消息运行时发送入口。'
	})

	register_routes_shared[MessageSender](mut app, mut &MessageSender{}, '/msg/sender', mut ctx)
}
