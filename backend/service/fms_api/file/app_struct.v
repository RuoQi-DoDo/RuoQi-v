module file

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.file', '本地文件', 'platform.system.files')]
pub struct File {
	App
}

pub struct FileRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &FileRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.file'
			summary:     '文件'
			description: '本地文件资源维护。'
			parent:      'fms'
		},
	]
}
