module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.platform_service.platform_api { PlatformApi }
import service.platform_service.platform_menu { PlatformMenu }
import service.platform_service.platform_dictionary { PlatformDictionary }
import service.platform_service.platform_configuration { PlatformConfiguration }

// 平台系统管理入口。
pub fn routes_platform_system(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[PlatformApi](mut &PlatformApi{}, '/platform/api', mut ctx)
	app.register_routes_platform[PlatformMenu](mut &PlatformMenu{}, '/platform/menu', mut ctx)
	app.register_routes_platform[PlatformDictionary](mut &PlatformDictionary{}, '/platform/dictionary',
		mut ctx)
	app.register_routes_platform[PlatformConfiguration](mut &PlatformConfiguration{},
		'/platform/configuration', mut ctx)
	routes_platform_system_base(mut app, mut ctx)
	routes_platform_system_files(mut app, mut ctx)
	routes_platform_system_jobs(mut app, mut ctx)
	routes_platform_system_messaging(mut app, mut ctx)
	routes_platform_system_payments(mut app, mut ctx)
}

pub fn openapi_tags_platform_system() []veb.OpenApiTagConfig {
	mut tags := [
		veb.OpenApiTagConfig{
			name:        'platform.system'
			summary:     '平台系统管理'
			description: '平台 API、菜单、字典和系统配置。'
			parent:      'platform'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.api'
			summary:     'API 注册'
			description: '平台接口资源注册与权限定义。'
			parent:      'platform.system'
			controllers: [typeof(PlatformApi{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.menu'
			summary:     '菜单'
			description: '平台菜单与导航配置。'
			parent:      'platform.system'
			controllers: [typeof(PlatformMenu{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.dictionary'
			summary:     '数据字典'
			description: '平台字典及字典明细。'
			parent:      'platform.system'
			controllers: [typeof(PlatformDictionary{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.configuration'
			summary:     '系统配置'
			description: '平台运行时配置项。'
			parent:      'platform.system'
			controllers: [typeof(PlatformConfiguration{}).name.trim_left('&')]
		},
	]
	tags << openapi_tags_platform_system_base()
	tags << openapi_tags_platform_system_files()
	tags << openapi_tags_platform_system_jobs()
	tags << openapi_tags_platform_system_messaging()
	tags << openapi_tags_platform_system_payments()
	return tags
}
