module emailprovider

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.messaging.email_provider', '邮件提供商', 'platform.system.messaging')]
pub struct EmailProvider {
	App
}
