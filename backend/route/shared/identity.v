module shared

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.iam_service.iam_api { Iam }
import service.iam_service.iam_api.authentication { Authentication }
import service.iam_service.iam_api.profile { Profile }
import service.iam_service.iam_api.token { Token }
import service.iam_service.iam_api.tenant { Tenant }

// =============================================================================
// 公共 IAM 路由注册 — 两个访问平面共同使用。
//
// 无需认证：auth（登录/注册/MFA）
// 仅认证（自服务）：profile / token / tenant — 已登录即可访问
// =============================================================================

pub fn routes_shared_iam(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	// 无需认证 —— 认证入口 + 注册 + MFA
	app.register_routes_no_auth[Iam](mut &Iam{}, '/iam', 'shared', mut ctx)
	app.register_routes_no_auth[Authentication](mut &Authentication{}, '/iam/auth', 'shared',
		mut ctx)

	// 仅认证（自服务）—— 已登录即可访问，不检查 team 权限
	app.register_routes_authenticated[Profile](mut &Profile{}, '/iam/profile', 'shared', mut ctx)
	app.register_routes_authenticated[Token](mut &Token{}, '/iam/token', 'shared', mut ctx)
	app.register_routes_authenticated[Tenant](mut &Tenant{}, '/iam/tenant', 'shared', mut ctx)
}

pub fn openapi_tags_shared_iam() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'iam'
			summary:     '身份与权限'
			description: '两个访问平面共同使用的登录、账号和令牌能力。'
		},
		veb.OpenApiTagConfig{
			name:        'iam.authentication'
			summary:     '认证'
			description: '账号注册、登录、验证码和密码重置。'
			parent:      'iam'
			controllers: [typeof(Authentication{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'iam.profile'
			summary:     '个人资料'
			description: '当前用户的个人资料维护。'
			parent:      'iam'
			controllers: [typeof(Profile{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'iam.token'
			summary:     '令牌'
			description: '访问令牌的查询、刷新和撤销。'
			parent:      'iam'
			controllers: [typeof(Token{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'iam.tenant_access'
			summary:     '租户入口'
			description: '当前登录用户可访问的租户。'
			parent:      'iam'
			controllers: [typeof(Tenant{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'iam.root'
			summary:     'IAM 入口'
			description: '身份服务根路由。'
			parent:      'iam'
			controllers: [typeof(Iam{}).name.trim_left('&')]
		},
	]
}
