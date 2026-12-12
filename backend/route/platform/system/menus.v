module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.platform_service.platform_menu { PlatformMenu }

pub fn routes_platform_system_menus(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[PlatformMenu](mut &PlatformMenu{}, '/platform/system/menus', mut ctx)
}

pub fn openapi_tags_platform_system_menus() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.menus'
			summary:     '菜单'
			description: '平台菜单和导航配置。'
			parent:      'platform.system'
			controllers: [typeof(PlatformMenu{}).name.trim_left('&')]
		},
	]
}
