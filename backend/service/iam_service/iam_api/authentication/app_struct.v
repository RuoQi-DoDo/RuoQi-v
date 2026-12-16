module authentication

import model { App }
import veb

pub struct Authentication {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Authentication) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'iam.authentication'
			summary:     '认证'
			description: '账号注册、登录、验证码和密码重置。'
			parent:      'iam'
		},
	]
}
