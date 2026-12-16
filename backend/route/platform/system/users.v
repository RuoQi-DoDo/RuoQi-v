module system

import route.runtime { AliasApp, register_routes_platform }
import log
import model { Context }
import service.iam_service.iam_api.user { User }

// 平台系统管理：用户。
pub fn routes_platform_system_users(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_system_openapi_groups(mut app)
	register_routes_platform[User](mut app, mut &User{}, '/platform/system/users', mut ctx)
}
