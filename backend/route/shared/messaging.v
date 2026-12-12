module shared

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.msg_api.messagesender { MessageSender }

// =============================================================================
// 消息运行时发送入口。
// =============================================================================

pub fn routes_shared_messaging(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	app.register_routes_shared[MessageSender](mut &MessageSender{}, '/msg/sender', mut ctx)
}

pub fn openapi_tags_shared_messaging() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'msg'
			summary:     '消息中心'
			description: '跨工作台的消息运行时发送入口。'
		},
		veb.OpenApiTagConfig{
			name:        'msg.sender'
			summary:     '消息发送'
			description: '邮件和短信发送入口。'
			parent:      'msg'
			controllers: [typeof(MessageSender{}).name.trim_left('&')]
		},
	]
}
