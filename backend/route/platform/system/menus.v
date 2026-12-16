module system

import route.runtime { AliasApp, register_routes_platform }
import log
import model { Context }
import service.platform_service.platform_menu { PlatformMenu }

pub fn routes_platform_system_menus(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_system_openapi_groups(mut app)
	register_routes_platform[PlatformMenu](mut app, mut &PlatformMenu{}, '/platform/system/menus',
		mut ctx)
}
