module system

import route.runtime { AliasApp }
import route.platform { register_platform_openapi_group }
import veb

// 平台系统路由共享的父级标签。重复调用由 veb 在收集阶段去重。
pub fn register_platform_system_openapi_groups(mut app AliasApp) {
	register_platform_openapi_group(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform.system'
		summary:     '平台系统管理'
		description: '平台用户、权限、菜单、配置和共享资源管理。'
		parent:      'platform'
	})
}
