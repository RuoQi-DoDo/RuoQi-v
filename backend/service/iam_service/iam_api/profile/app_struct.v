module profile

import model { App }
import veb

pub struct Profile {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Profile) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'iam.profile'
			summary:     '个人资料'
			description: '当前用户的个人资料维护。'
			parent:      'iam'
		},
	]
}
