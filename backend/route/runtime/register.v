module runtime

import log
import veb
import model { App, Context }
import adapter.datascope { ScopeConfig, ScopeField }
import middleware

// 通用中间件设置函数 - 减少代码重复
fn common_middleware(mut ctrl App, mut ctx Context) {
	ctrl.use(middleware.cores_middleware_generic())
	ctrl.use(middleware.logger_middleware_generic())
	ctrl.use(middleware.config_middle(ctx.config, ctx.jwt_alg, ctx.verification_tokens))
	ctrl.use(middleware.db_middleware(ctx.dbpool))
	ctrl.use(middleware.locale_middleware(ctx.locale))
}

pub fn register_routes_no_auth[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = []map[string][]string{}
	common_middleware(mut ctrl.App, mut ctx)
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

pub fn register_routes_authenticated[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_identity_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

// register_routes_business_identity — 外部账号认证 + realm 隔离。
// 用于仅需要确定外部账号身份、暂不要求租户/团队上下文的商业端接口。
pub fn register_routes_business_identity[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_external_identity_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

pub fn register_routes_platform[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_full_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

pub fn register_routes_shared[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_shared_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

// register_routes_scoped — 身份认证 + 租户成员校验 + datascope 隔离
// 用于：会员端、顾客端等需要租户数据隔离但不需要 team 权限的端点
pub fn register_routes_scoped[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_scoped_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.tenant_id, ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

// register_routes_business_tenant_owner — 身份认证 + Tenant 唯一所有者校验 + tenant_id 隔离。
// 用于商户工作台中的租户级管理接口，不使用门户成员关系代替 Tenant 所有权。
pub fn register_routes_business_tenant_owner[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_tenant_owner_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.tenant_id, ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

pub fn register_routes_business_team[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_tenant_team_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [
			ScopeField.tenant_id,
			ScopeField.team_id,
			ScopeField.realm,
		]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}

pub fn register_routes_platform_team[T](mut app AliasApp, mut ctrl T, url_path string, mut ctx Context) {
	app.openapi_controller_security[typeof(ctrl).name.trim_left('&')] = openapi_secured_security()
	ctrl.use(middleware.iam_platform_team_middleware())
	common_middleware(mut ctrl.App, mut ctx)
	ctrl.use(middleware.datascope_middleware(ScopeConfig{
		enabled_fields: [ScopeField.team_id, ScopeField.realm]
	}))
	app.register_controller[T, Context](url_path, mut ctrl) or { log.error('${err}') }
	ctrl.route_use('${url_path}/*', veb.encode_auto[Context]())
}
