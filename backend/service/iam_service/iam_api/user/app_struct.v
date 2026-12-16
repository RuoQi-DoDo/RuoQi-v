module user

import model { App }
import veb

pub struct User {
	App
}

@[veb.OpenApiTagProvider]
fn (app &User) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.users'
			summary:     '平台用户'
			description: '平台运营账号维护。'
			parent:      'platform.system'
		},
	]
}
