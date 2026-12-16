module platform

import route.runtime { AliasApp, register_routes_platform_team }
import log
import model { Context }
import service.platform_service.platform_team { PlatformTeam }

pub fn routes_platform_team(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_openapi_group(mut app)
	register_routes_platform_team[PlatformTeam](mut app, mut &PlatformTeam{}, '/platform/teams',
		mut ctx)
}
