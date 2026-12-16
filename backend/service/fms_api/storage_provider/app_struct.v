module storage_provider

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.storage_provider', '存储提供商', 'platform.system.files')]
pub struct StorageProvider {
	App
}

pub struct StorageProviderRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &StorageProviderRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.storage_provider'
			summary:     '存储提供商'
			description: '对象存储和本地存储提供商配置。'
			parent:      'fms'
		},
	]
}
