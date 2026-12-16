module team_department

import model { App }
import veb

pub struct TeamDepartment {
	App
}

@[veb.OpenApiTagProvider]
fn (app &TeamDepartment) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.team.department'
			summary:     '部门'
			description: '团队部门维护。'
			parent:      'business.team'
		},
	]
}
