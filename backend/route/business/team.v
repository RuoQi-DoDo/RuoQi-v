module business

import route.runtime { AliasApp, register_routes_business_team }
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
	register_business_openapi_group(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'business.team'
		summary:     '团队'
		description: '商户下的团队、成员、部门、岗位和权限管理。'
		parent:      'business'
	})

	// 团队 CRUD + 成员 + 权限
	register_routes_business_team[TeamCore](mut app, mut &TeamCore{},
		'/business/tenants/teams/core', mut ctx)

	// 部门管理
	register_routes_business_team[TeamDepartment](mut app, mut &TeamDepartment{},
		'/business/tenants/teams/departments',
		mut ctx)

	// 岗位管理
	register_routes_business_team[TeamPosition](mut app, mut &TeamPosition{},
		'/business/tenants/teams/positions',
		mut ctx)
}
