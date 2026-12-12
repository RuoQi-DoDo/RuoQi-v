module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.base_api.currency { Currency }
import service.base_api.language { Language }
import service.base_api.region { Region }
import service.base_api.region_adm_div { RegionAdmDiv }
import service.base_api.utc { Utc }

// 平台基础数据管理入口。各端只读入口由 shared/base.v 提供。
pub fn routes_platform_system_base(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[Currency](mut &Currency{}, '/platform/system/base/currency', mut ctx)
	app.register_routes_platform[Language](mut &Language{}, '/platform/system/base/language', mut ctx)
	app.register_routes_platform[Region](mut &Region{}, '/platform/system/base/region', mut ctx)
	app.register_routes_platform[RegionAdmDiv](mut &RegionAdmDiv{},
		'/platform/system/base/region_adm_div', mut ctx)
	app.register_routes_platform[Utc](mut &Utc{}, '/platform/system/base/utc', mut ctx)
}

pub fn openapi_tags_platform_system_base() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.base'
			summary:     '基础数据管理'
			description: '平台维护国家地区、语言、货币和时区主数据。'
			parent:      'platform.system'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.base.currency'
			summary:     '货币管理'
			parent:      'platform.system.base'
			controllers: [typeof(Currency{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.base.language'
			summary:     '语言管理'
			parent:      'platform.system.base'
			controllers: [typeof(Language{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.base.region'
			summary:     '国家地区管理'
			parent:      'platform.system.base'
			controllers: [typeof(Region{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.base.region_adm_div'
			summary:     '行政区划管理'
			parent:      'platform.system.base'
			controllers: [typeof(RegionAdmDiv{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.base.utc'
			summary:     '时区管理'
			parent:      'platform.system.base'
			controllers: [typeof(Utc{}).name.trim_left('&')]
		},
	]
}
