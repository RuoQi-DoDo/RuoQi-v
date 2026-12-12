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
	// Controller ownership is recorded at registration time, so surface
	// documents do not depend on URL prefixes.
	openapi_controller_groups map[string]string
	// Passed directly to veb.OpenApiConfig.controller_security.
	openapi_controller_security map[string][]map[string][]string = map[string][]map[string][]string{}
}

// init_server stores the veb server handle for graceful shutdown.
pub fn (mut app AliasApp) init_server(server &veb.Server) {
	app.server = server
}

// request_shutdown notifies the main app lifecycle once without blocking.
pub fn (app &AliasApp) request_shutdown() {
	app.shutdown_signal.try_push(true)
}
