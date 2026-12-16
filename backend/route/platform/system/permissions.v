module system

import route.runtime { AliasApp, register_routes_platform }
import log
import veb
import model { Context }
import service.iam_service.iam_api.apikey { ApiKey }
import service.iam_service.iam_api.platform_role { PlatformRole }

// 平台系统管理：角色、权限和 API Key。
pub fn routes_platform_system_permissions(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	register_platform_system_openapi_groups(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform.system.permissions'
		summary:     '权限'
		description: '平台角色、菜单/API 授权和访问密钥。'
		parent:      'platform.system'
	})
	register_routes_platform[ApiKey](mut app, mut &ApiKey{}, '/platform/system/api-keys', mut ctx)
	register_routes_platform[PlatformRole](mut app, mut &PlatformRole{}, '/platform/system/roles',
		mut ctx)
}
