module runtime

import veb
import model { Context }

// openapi_business_surface contains the complete API set used by the business
// workbench, including APIs owned by route/shared.
fn openapi_business_surface() OpenApiSurface {
	return OpenApiSurface{
		name:   'business'
		label:  '商户端'
		groups: ['business', 'base', 'iam', 'fms', 'msg', 'pay']
	}
}

@[description: '返回商户端路由平面的 OpenAPI 3.2 文档。']
@[veb.OpenApiSummary('返回商户端路由平面的 OpenAPI 3.2 文档')]
@['/static/openapi/business.json'; get]
fn (app &AliasApp) openapi_business_json(mut ctx Context) veb.Result {
	return app.openapi_surface_json_response(mut ctx, 'business')
}
