module language

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.base.language', '语言管理', 'platform.system.base')]
pub struct Language {
	App
}

pub struct LanguageRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &LanguageRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base.language'
			summary:     '语言'
			description: '系统支持语言查询。'
			parent:      'base'
		},
	]
}
