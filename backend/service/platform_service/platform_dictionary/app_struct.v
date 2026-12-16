module platform_dictionary

import model { App }
import veb

pub struct PlatformDictionary {
	App
}

@[veb.OpenApiTagProvider]
fn (app &PlatformDictionary) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.dictionary'
			summary:     '数据字典'
			description: '平台字典及字典明细。'
			parent:      'platform.system'
		},
	]
}
