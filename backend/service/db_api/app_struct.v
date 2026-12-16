module db_api

import model { App }
import veb

pub struct Database {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Database) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'system.database'
			summary:     '数据库维护'
			description: '数据库初始化与维护接口。'
			parent:      'system'
		},
	]
}
