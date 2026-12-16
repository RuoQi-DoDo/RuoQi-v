module messagesender

import model { App }
import veb

pub struct MessageSender {
	App
}

@[veb.OpenApiTagProvider]
fn (app &MessageSender) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'msg.sender'
			summary:     '消息发送'
			description: '邮件和短信发送入口。'
			parent:      'msg'
		},
	]
}
