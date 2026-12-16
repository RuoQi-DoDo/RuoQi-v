module iam_token

import model { App }
import veb

pub struct Token {
	App
}

@[veb.OpenApiTagProvider]
fn (app &Token) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'iam.token'
			summary:     '令牌'
			description: '访问令牌的查询、刷新和撤销。'
			parent:      'iam'
		},
	]
}
