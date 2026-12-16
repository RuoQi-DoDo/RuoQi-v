module platform_team

import model { App }
import veb

pub struct PlatformTeam {
	App
}

@[veb.OpenApiTagProvider]
fn (app &PlatformTeam) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.team'
			summary:     '平台团队'
			description: '平台运营账号使用的团队、成员和权限管理。'
			parent:      'platform'
		},
	]
}
