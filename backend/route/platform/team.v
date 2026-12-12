module platform

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.platform_service.platform_team { PlatformTeam }

pub fn routes_platform_team(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform_team[PlatformTeam](mut &PlatformTeam{}, '/platform/teams', mut ctx)
}

pub fn openapi_tags_platform_team() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.team'
			summary:     '平台团队'
			description: '平台运营账号使用的团队、成员和权限管理。'
			parent:      'platform'
			controllers: [typeof(PlatformTeam{}).name.trim_left('&')]
		},
	]
}
