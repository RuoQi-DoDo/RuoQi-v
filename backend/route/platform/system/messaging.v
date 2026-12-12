module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.msg_api.emaillog { EmailLog }
import service.msg_api.emailprovider { EmailProvider }
import service.msg_api.smslog { SmsLog }
import service.msg_api.smsprovider { SmsProvider }

// 平台消息配置、日志和模板管理入口。
pub fn routes_platform_system_messaging(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[EmailLog](mut &EmailLog{},
		'/platform/system/messaging/email-logs', mut ctx)
	app.register_routes_platform[EmailProvider](mut &EmailProvider{},
		'/platform/system/messaging/email-providers', mut ctx)
	app.register_routes_platform[SmsLog](mut &SmsLog{}, '/platform/system/messaging/sms-logs',
		mut ctx)
	app.register_routes_platform[SmsProvider](mut &SmsProvider{},
		'/platform/system/messaging/sms-providers', mut ctx)
}

pub fn openapi_tags_platform_system_messaging() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.messaging'
			summary:     '消息配置与日志'
			description: '平台维护邮件、短信提供商和发送日志。'
			parent:      'platform.system'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.messaging.email_log'
			summary:     '邮件日志'
			parent:      'platform.system.messaging'
			controllers: [typeof(EmailLog{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.messaging.email_provider'
			summary:     '邮件提供商'
			parent:      'platform.system.messaging'
			controllers: [typeof(EmailProvider{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.messaging.sms_log'
			summary:     '短信日志'
			parent:      'platform.system.messaging'
			controllers: [typeof(SmsLog{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.messaging.sms_provider'
			summary:     '短信提供商'
			parent:      'platform.system.messaging'
			controllers: [typeof(SmsProvider{}).name.trim_left('&')]
		},
	]
}
