module system

import route.runtime { AliasApp, register_routes_platform }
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
	register_platform_system_openapi_groups(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform.system.messaging'
		summary:     '消息配置与日志'
		description: '平台维护邮件、短信提供商和发送日志。'
		parent:      'platform.system'
	})
	register_routes_platform[EmailLog](mut app, mut &EmailLog{},
		'/platform/system/messaging/email-logs', mut ctx)
	register_routes_platform[EmailProvider](mut app, mut &EmailProvider{},
		'/platform/system/messaging/email-providers', mut ctx)
	register_routes_platform[SmsLog](mut app, mut &SmsLog{}, '/platform/system/messaging/sms-logs',
		mut ctx)
	register_routes_platform[SmsProvider](mut app, mut &SmsProvider{},
		'/platform/system/messaging/sms-providers', mut ctx)
}
