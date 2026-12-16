module region_adm_div

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.base.region_adm_div', '行政区划管理', 'platform.system.base')]
pub struct RegionAdmDiv {
	App
}

pub struct RegionAdmDivRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &RegionAdmDivRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base.region_adm_div'
			summary:     '行政区划'
			description: '国家地区下级行政区划查询。'
			parent:      'base'
		},
	]
}
