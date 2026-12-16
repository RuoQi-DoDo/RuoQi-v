module region

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.base.region', '国家地区管理', 'platform.system.base')]
pub struct Region {
	App
}

pub struct RegionRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &RegionRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base.region'
			summary:     '国家与地区'
			description: '国家地区主数据查询。'
			parent:      'base'
		},
	]
}
