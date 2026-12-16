module system

import route.runtime { AliasApp, register_routes_platform }
import log
import model { Context }
import service.platform_service.platform_dictionary { PlatformDictionary }

pub fn routes_platform_system_dictionary(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_system_openapi_groups(mut app)
	register_routes_platform[PlatformDictionary](mut app, mut &PlatformDictionary{},
		'/platform/system/dictionary', mut ctx)
}
