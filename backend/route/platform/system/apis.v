module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.platform_service.platform_api { PlatformApi }

pub fn routes_platform_system_apis(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[PlatformApi](mut &PlatformApi{}, '/platform/system/apis', mut ctx)
}

pub fn openapi_tags_platform_system_apis() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.apis'
			summary:     'API 注册'
			description: '平台接口资源和权限定义。'
			parent:      'platform.system'
			controllers: [typeof(PlatformApi{}).name.trim_left('&')]
		},
	]
}
