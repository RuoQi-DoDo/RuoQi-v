module route

import veb
import route.runtime { AliasApp }
import route.platform as platform_routes
import route.platform.system as platform_system_routes
import route.shared as shared_routes
import route.business as business_routes
import route.internal as internal_routes

// openapi_tags combines the public OpenAPI taxonomy contributed by each route
// domain. Keep controller mappings next to their register_routes_* function.
pub fn openapi_tags() []veb.OpenApiTagConfig {
	mut tags := shared_routes.openapi_tags_shared_base()
	tags << shared_routes.openapi_tags_shared_iam()
	tags << shared_routes.openapi_tags_shared_files()
	tags << shared_routes.openapi_tags_shared_messaging()
	tags << shared_routes.openapi_tags_shared_payments()
	tags << openapi_tags_platform_root()
	tags << platform_system_routes.openapi_tags_platform_system_users()
	tags << platform_system_routes.openapi_tags_platform_system_permissions()
	tags << platform_system_routes.openapi_tags_platform_system_menus()
	tags << platform_system_routes.openapi_tags_platform_system_settings()
	tags << platform_system_routes.openapi_tags_platform_system_apis()
	tags << platform_system_routes.openapi_tags_platform_system_dictionary()
	tags << platform_system_routes.openapi_tags_platform_system_base()
	tags << platform_system_routes.openapi_tags_platform_system_files()
	tags << platform_system_routes.openapi_tags_platform_system_jobs()
	tags << platform_system_routes.openapi_tags_platform_system_messaging()
	tags << platform_system_routes.openapi_tags_platform_system_payments()
	tags << platform_routes.openapi_tags_platform_team()
	tags << business_routes.openapi_tags_business_tenant()
	tags << business_routes.openapi_tags_business_team()
	tags << openapi_tags_system()
	tags << openapi_tags_system_docs()
	tags << internal_routes.openapi_tags_internal_mcp()
	tags << internal_routes.openapi_tags_internal_database()
	return tags
}

fn openapi_tags_platform_root() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform'
			summary:     '平台管理'
			description: '平台运营账号使用的系统、租户、团队和产品管理能力。'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system'
			summary:     '平台系统管理'
			description: '平台用户、权限、菜单、配置和共享资源管理。'
			parent:      'platform'
		},
	]
}

fn openapi_tags_system_docs() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'system.docs'
			summary:     '文档与入口'
			description: 'API 文档、健康入口和本地化辅助接口。'
			parent:      'system'
			controllers: [typeof(AliasApp{}).name.trim_left('&')]
		},
	]
}

fn openapi_tags_system() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'system'
			summary:     '系统'
			description: '运行时文档、MCP 和数据库维护。'
		},
	]
}
