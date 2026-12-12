module shared

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.base_api.currency { CurrencyRead }
import service.base_api.language { LanguageRead }
import service.base_api.region { RegionRead }
import service.base_api.region_adm_div { RegionAdmDivRead }
import service.base_api.utc { UtcRead }

pub fn routes_shared_base(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	// 各端共享只读入口；写管理由 platform/system/base.v 暴露。
	app.register_routes_no_auth[CurrencyRead](mut &CurrencyRead{}, '/base/currency', 'shared',
		mut ctx)
	app.register_routes_no_auth[LanguageRead](mut &LanguageRead{}, '/base/language', 'shared',
		mut ctx)
	app.register_routes_no_auth[RegionRead](mut &RegionRead{}, '/base/region', 'shared', mut ctx)
	app.register_routes_no_auth[RegionAdmDivRead](mut &RegionAdmDivRead{}, '/base/region_adm_div',
		'shared', mut ctx)
	app.register_routes_no_auth[UtcRead](mut &UtcRead{}, '/base/utc', 'shared', mut ctx)
}

pub fn openapi_tags_shared_base() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base'
			summary:     '基础数据'
			description: '国家地区、语言、货币和时区等公共基础资料的只读查询。'
		},
		veb.OpenApiTagConfig{
			name:        'base.currency'
			summary:     '货币'
			description: '基础货币资料查询。'
			parent:      'base'
			controllers: [typeof(CurrencyRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'base.language'
			summary:     '语言'
			description: '系统支持语言查询。'
			parent:      'base'
			controllers: [typeof(LanguageRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'base.region'
			summary:     '国家与地区'
			description: '国家地区主数据查询。'
			parent:      'base'
			controllers: [typeof(RegionRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'base.region_adm_div'
			summary:     '行政区划'
			description: '国家地区下级行政区划查询。'
			parent:      'base'
			controllers: [typeof(RegionAdmDivRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'base.utc'
			summary:     '时区'
			description: 'UTC 时区偏移资料查询。'
			parent:      'base'
			controllers: [typeof(UtcRead{}).name.trim_left('&')]
		},
	]
}
