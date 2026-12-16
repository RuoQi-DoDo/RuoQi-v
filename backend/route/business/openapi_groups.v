module business

import route.runtime { AliasApp }
import veb

// Business 根标签由 team / tenant 两个可独立启用的路由域共同复用。
pub fn register_business_openapi_group(mut app AliasApp) {
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'business'
		summary:     '商户工作台'
		description: '外部账号访问自己拥有或加入的商户、团队和应用。'
	})
}
