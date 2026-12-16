module platform_menu

import model { App }
import veb

pub struct PlatformMenu {
	App
}

@[veb.OpenApiTagProvider]
fn (app &PlatformMenu) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.menus'
			summary:     '菜单'
			description: '平台菜单和导航配置。'
			parent:      'platform.system'
		},
	]
}
