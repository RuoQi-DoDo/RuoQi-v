module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.platform_service.platform_configuration { PlatformConfiguration }

pub fn routes_platform_system_settings(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[PlatformConfiguration](mut &PlatformConfiguration{},
		'/platform/system/settings', mut ctx)
}

pub fn openapi_tags_platform_system_settings() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.settings'
			summary:     '系统设置'
			description: '平台通用、本地化、邮件和认证配置。'
			parent:      'platform.system'
			controllers: [typeof(PlatformConfiguration{}).name.trim_left('&')]
		},
	]
}
