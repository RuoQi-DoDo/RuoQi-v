module shared

import route.runtime {
	AliasApp,
	register_routes_authenticated,
	register_routes_business_identity,
	register_routes_no_auth,
}
import log
import veb
import model { Context }
import service.iam_service.iam_api { Iam }
import service.iam_service.iam_api.authentication { Authentication }
import service.iam_service.iam_api.profile { Profile }
import service.iam_service.iam_api.iam_token { Token }
import service.iam_service.iam_api.tenant { Tenant }

// =============================================================================
// 公共 IAM 路由注册 — 两个访问平面共同使用。
//
// 无需认证：auth（登录/注册/MFA）
// 双端自服务：profile / token
// 外部账号自服务：tenant — 只允许 realm=external
// =============================================================================

pub fn routes_shared_iam(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'iam'
		summary:     '身份与权限'
		description: '两个访问平面共同使用的登录、账号和令牌能力。'
	})

	// 无需认证 —— 认证入口 + 注册 + MFA
	register_routes_no_auth[Iam](mut app, mut &Iam{}, '/iam', mut ctx)
	register_routes_no_auth[Authentication](mut app, mut &Authentication{}, '/iam/auth',
		mut ctx)

	// 仅认证（自服务）—— 已登录即可访问，不检查 team 权限
	register_routes_authenticated[Profile](mut app, mut &Profile{}, '/iam/profile', mut ctx)
	register_routes_authenticated[Token](mut app, mut &Token{}, '/iam/token', mut ctx)
	register_routes_business_identity[Tenant](mut app, mut &Tenant{}, '/iam/tenant', mut ctx)
}
