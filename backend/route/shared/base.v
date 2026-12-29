module shared

import route.runtime { AliasApp, register_routes_no_auth }
import log
import veb
import model { Context }
import service.base_api.currency { CurrencyRead }
import service.base_api.language { LanguageRead }
import service.base_api.region { RegionRead }
import service.base_api.region_adm_div { RegionAdmDivRead }
import service.base_api.timezone { TimeZoneRead }
import service.base_api.utc { UtcRead }

pub fn routes_shared_base(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'base'
		summary:     '基础数据'
		description: '国家地区、语言、货币和时区等公共基础资料的只读查询。'
	})

	// 各端共享只读入口；写管理由 platform/system/base.v 暴露。
	register_routes_no_auth[CurrencyRead](mut app, mut &CurrencyRead{}, '/base/currency',
		mut ctx)
	register_routes_no_auth[LanguageRead](mut app, mut &LanguageRead{}, '/base/language',
		mut ctx)
	register_routes_no_auth[RegionRead](mut app, mut &RegionRead{}, '/base/region', mut ctx)
	register_routes_no_auth[RegionAdmDivRead](mut app, mut &RegionAdmDivRead{},
		'/base/region_adm_div', mut ctx)
	register_routes_no_auth[TimeZoneRead](mut app, mut &TimeZoneRead{}, '/base/timezone',
		mut ctx)
	register_routes_no_auth[UtcRead](mut app, mut &UtcRead{}, '/base/utc', mut ctx)
}
