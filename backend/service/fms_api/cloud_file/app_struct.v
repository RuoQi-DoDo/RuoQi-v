module cloud_file

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.cloud_file', '云文件', 'platform.system.files')]
pub struct CloudFile {
	App
}

pub struct CloudFileRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &CloudFileRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.cloud_file'
			summary:     '云文件'
			description: '云文件资源维护。'
			parent:      'fms'
		},
	]
}
