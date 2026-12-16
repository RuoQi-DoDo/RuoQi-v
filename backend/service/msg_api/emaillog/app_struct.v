module emaillog

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.messaging.email_log', '邮件日志', 'platform.system.messaging')]
pub struct EmailLog {
	App
}
