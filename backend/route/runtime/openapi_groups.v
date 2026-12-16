module runtime

import veb

// Root runtime routes and internal maintenance routes share this parent tag.
pub fn register_system_openapi_group(mut app AliasApp) {
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'system'
		summary:     '系统'
		description: '运行时文档、MCP 和数据库维护。'
	})
}
