module cloud_file_tag

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.cloud_file_tag', '云文件标签', 'platform.system.files')]
pub struct CloudFileTag {
	App
}

pub struct CloudFileTagRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &CloudFileTagRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.cloud_file_tag'
			summary:     '云文件标签'
			description: '云文件标签维护。'
			parent:      'fms'
		},
	]
}
