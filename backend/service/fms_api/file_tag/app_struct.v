module file_tag

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.file_tag', '文件标签', 'platform.system.files')]
pub struct FileTag {
	App
}

pub struct FileTagRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &FileTagRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.file_tag'
			summary:     '文件标签'
			description: '本地文件标签维护。'
			parent:      'fms'
		},
	]
}
