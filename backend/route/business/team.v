module business

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.team_service.team_core { TeamCore }
import service.team_service.team_department { TeamDepartment }
import service.team_service.team_position { TeamPosition }

// =============================================================================
// Business / Team 路由注册 — 外部账号团队管理（IAM 认证 + datascope）
// =============================================================================

pub fn routes_business_team(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	// 团队 CRUD + 成员 + 权限
	app.register_routes_business_team[TeamCore](mut &TeamCore{}, '/business/tenants/teams/core', mut ctx)

	// 部门管理
	app.register_routes_business_team[TeamDepartment](mut &TeamDepartment{},
		'/business/tenants/teams/departments',
		mut ctx)

	// 岗位管理
	app.register_routes_business_team[TeamPosition](mut &TeamPosition{},
		'/business/tenants/teams/positions',
		mut ctx)
}

pub fn openapi_tags_business_team() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'business.team'
			summary:     '团队'
			description: '商户下的团队、成员、部门、岗位和权限管理。'
			parent:      'business'
		},
		veb.OpenApiTagConfig{
			name:        'business.team.core'
			summary:     '团队管理'
			description: '团队、成员和角色权限。'
			parent:      'business.team'
			controllers: [typeof(TeamCore{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'business.team.department'
			summary:     '部门'
			description: '团队部门维护。'
			parent:      'business.team'
			controllers: [typeof(TeamDepartment{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'business.team.position'
			summary:     '岗位'
			description: '团队岗位维护。'
			parent:      'business.team'
			controllers: [typeof(TeamPosition{}).name.trim_left('&')]
		},
	]
}
