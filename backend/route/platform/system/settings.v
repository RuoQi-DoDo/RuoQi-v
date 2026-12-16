module system

import route.runtime { AliasApp, register_routes_platform }
import log
import model { Context }
import service.platform_service.platform_configuration { PlatformConfiguration }

pub fn routes_platform_system_settings(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_system_openapi_groups(mut app)
	register_routes_platform[PlatformConfiguration](mut app, mut &PlatformConfiguration{},
		'/platform/system/settings', mut ctx)
}
