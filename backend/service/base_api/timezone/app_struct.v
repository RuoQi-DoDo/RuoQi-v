module timezone

import model { App }
import sync
import veb

@[veb.OpenApiControllerTag('platform.system.base.timezone', '时区数据库', 'platform.system.base')]
@[heap]
pub struct TimeZone {
	App
mut:
	sync_lock &sync.Mutex = sync.new_mutex()
}

pub struct TimeZoneRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TimeZoneRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base.timezone'
			summary:     '时区数据库'
			description: '当前时区渠道与时区数据库只读查询。'
			parent:      'base'
		},
	]
}
