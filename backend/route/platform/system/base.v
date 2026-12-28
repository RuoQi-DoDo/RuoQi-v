module system

import route.runtime { AliasApp, register_routes_platform }
import log
import veb
import model { Context }
import service.base_api.currency { Currency }
import service.base_api.language { Language }
import service.base_api.region { Region }
import service.base_api.region_adm_div { RegionAdmDiv }
import service.base_api.timezone { TimeZone }
import service.base_api.utc { Utc }

// 平台基础数据管理入口。各端只读入口由 shared/base.v 提供。
pub fn routes_platform_system_base(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_system_openapi_groups(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform.system.base'
		summary:     '基础数据管理'
		description: '平台维护国家地区、语言、货币和时区主数据。'
		parent:      'platform.system'
	})
	register_routes_platform[Currency](mut app, mut &Currency{}, '/platform/system/base/currency',
		mut ctx)
	register_routes_platform[Language](mut app, mut &Language{}, '/platform/system/base/language',
		mut ctx)
	register_routes_platform[Region](mut app, mut &Region{}, '/platform/system/base/region', mut ctx)
	register_routes_platform[RegionAdmDiv](mut app, mut &RegionAdmDiv{},
		'/platform/system/base/region_adm_div', mut ctx)
	register_routes_platform[TimeZone](mut app, mut &TimeZone{}, '/platform/system/base/timezone',
		mut ctx)
	register_routes_platform[Utc](mut app, mut &Utc{}, '/platform/system/base/utc', mut ctx)
}
