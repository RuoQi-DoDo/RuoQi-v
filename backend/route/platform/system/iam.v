module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.iam_service.iam_api.user { User }
import service.iam_service.iam_api.apikey { ApiKey }
import service.iam_service.iam_api.platform_role { PlatformRole }

// 平台 IAM 管理入口。公共登录和自服务仍由 shared/identity.v 注册。
pub fn routes_platform_iam(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[User](mut &User{}, '/iam/user', mut ctx)
	app.register_routes_platform[ApiKey](mut &ApiKey{}, '/iam/apikey', mut ctx)
	app.register_routes_platform[PlatformRole](mut &PlatformRole{}, '/platform/roles', mut ctx)
}

pub fn openapi_tags_platform_iam() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.iam.user'
			summary:     '平台用户'
			description: '平台运营账号维护。'
			parent:      'platform.iam'
			controllers: [typeof(User{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.iam.api_key'
			summary:     '平台 API Key'
			description: '平台开放接口访问密钥。'
			parent:      'platform.iam'
			controllers: [typeof(ApiKey{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.iam.role'
			summary:     '平台角色'
			description: '平台运营账号角色及其 API、菜单权限。'
			parent:      'platform.iam'
			controllers: [typeof(PlatformRole{}).name.trim_left('&')]
		},
	]
}
