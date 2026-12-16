module runtime

import veb
import model { App }
import mcp

pub struct AliasApp {
	App
pub mut:
	mcp_server &mcp.Server = unsafe { nil }
	// openapi_document is built after all conditional routes are registered.
	// It is served directly by GET /openapi.json and never read from a stale file.
	openapi_document veb.OpenApiDocument
	openapi_ready    bool
	// Surface documents are filtered from the complete route document at startup.
	// Keys are platform, business, shared and internal.
	openapi_surface_json map[string]string
	// Passed directly to veb.OpenApiConfig.controller_security.
	openapi_controller_security map[string][]map[string][]string = map[string][]map[string][]string{}
}

@[veb.OpenApiTagProvider]
fn (app &AliasApp) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'system.docs'
			summary:     '文档与入口'
			description: 'API 文档、健康入口和本地化辅助接口。'
			parent:      'system'
		},
	]
}

// init_server stores the veb server handle for graceful shutdown.
pub fn init_server(mut app AliasApp, server &veb.Server) {
	app.server = server
}

// request_shutdown notifies the main app lifecycle once without blocking.
pub fn request_shutdown(app &AliasApp) {
	app.shutdown_signal.try_push(true)
}
