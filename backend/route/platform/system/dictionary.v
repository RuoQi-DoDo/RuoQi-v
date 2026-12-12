module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.platform_service.platform_dictionary { PlatformDictionary }

pub fn routes_platform_system_dictionary(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[PlatformDictionary](mut &PlatformDictionary{},
		'/platform/system/dictionary', mut ctx)
}

pub fn openapi_tags_platform_system_dictionary() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.dictionary'
			summary:     '数据字典'
			description: '平台字典及字典明细。'
			parent:      'platform.system'
			controllers: [typeof(PlatformDictionary{}).name.trim_left('&')]
		},
	]
}
