module platform_configuration

import model { App }
import veb

pub struct PlatformConfiguration {
	App
}

@[veb.OpenApiTagProvider]
fn (app &PlatformConfiguration) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.settings'
			summary:     '系统设置'
			description: '平台通用、本地化、邮件和认证配置。'
			parent:      'platform.system'
		},
	]
}
