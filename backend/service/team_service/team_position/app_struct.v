module team_position

import model { App }
import veb

pub struct TeamPosition {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TeamPosition) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.team.position'
			summary:     '岗位'
			description: '团队岗位维护。'
			parent:      'business.team'
		},
	]
}
