module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.iam_service.iam_api.apikey { ApiKey }
import service.iam_service.iam_api.platform_role { PlatformRole }

// 平台系统管理：角色、权限和 API Key。
pub fn routes_platform_system_permissions(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[ApiKey](mut &ApiKey{}, '/platform/system/api-keys', mut ctx)
	app.register_routes_platform[PlatformRole](mut &PlatformRole{}, '/platform/system/roles', mut ctx)
}

pub fn openapi_tags_platform_system_permissions() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.permissions'
			summary:     '权限'
			description: '平台角色、菜单/API 授权和访问密钥。'
			parent:      'platform.system'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.permissions.role'
			summary:     '平台角色'
			parent:      'platform.system.permissions'
			controllers: [typeof(PlatformRole{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.permissions.api_key'
			summary:     '平台 API Key'
			parent:      'platform.system.permissions'
			controllers: [typeof(ApiKey{}).name.trim_left('&')]
		},
	]
}
