module platform_api

import model { App }
import veb

pub struct PlatformApi {
	App
}

@[veb.OpenApiTagProvider]
fn (app &PlatformApi) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.apis'
			summary:     'API 注册'
			description: '平台接口资源和权限定义。'
			parent:      'platform.system'
		},
	]
}
