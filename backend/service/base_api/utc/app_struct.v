module utc

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.base.utc', '时区管理', 'platform.system.base')]
pub struct Utc {
	App
}

pub struct UtcRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &UtcRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base.utc'
			summary:     '时区'
			description: 'UTC 时区偏移资料查询。'
			parent:      'base'
		},
	]
}
