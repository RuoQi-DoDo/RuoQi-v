module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.iam_service.iam_api.user { User }

// 平台系统管理：用户。
pub fn routes_platform_system_users(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[User](mut &User{}, '/platform/system/users', mut ctx)
}

pub fn openapi_tags_platform_system_users() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.users'
			summary:     '平台用户'
			description: '平台运营账号维护。'
			parent:      'platform.system'
			controllers: [typeof(User{}).name.trim_left('&')]
		},
	]
}
