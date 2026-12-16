module currency

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.base.currency', '货币管理', 'platform.system.base')]
pub struct Currency {
	App
}

pub struct CurrencyRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &CurrencyRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'base.currency'
			summary:     '货币'
			description: '基础货币资料查询。'
			parent:      'base'
		},
	]
}
