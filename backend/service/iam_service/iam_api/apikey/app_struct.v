module apikey

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.permissions.api_key', '平台 API Key', 'platform.system.permissions')]
pub struct ApiKey {
	App
}
