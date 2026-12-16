module platform_role

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.permissions.role', '平台角色', 'platform.system.permissions')]
pub struct PlatformRole {
	App
}
