module team_core

import model { App }
import veb

pub struct TeamCore {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TeamCore) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.team.core'
			summary:     '团队管理'
			description: '团队、成员和角色权限。'
			parent:      'business.team'
		},
	]
}
