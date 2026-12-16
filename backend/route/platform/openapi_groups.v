module platform

import route.runtime { AliasApp }
import veb

// Platform 根标签由 team / system 两个路由域共同复用。
pub fn register_platform_openapi_group(mut app AliasApp) {
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform'
		summary:     '平台管理'
		description: '平台运营账号使用的系统、租户、团队和产品管理能力。'
	})
}
