module smslog

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.messaging.sms_log', '短信日志', 'platform.system.messaging')]
pub struct SmsLog {
	App
}
