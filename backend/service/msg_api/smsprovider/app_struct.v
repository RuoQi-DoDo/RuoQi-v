module smsprovider

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.messaging.sms_provider', '短信提供商', 'platform.system.messaging')]
pub struct SmsProvider {
	App
}
