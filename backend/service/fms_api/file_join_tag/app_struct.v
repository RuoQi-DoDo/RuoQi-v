module file_join_tag

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.file_join_tag', '文件标签关联', 'platform.system.files')]
pub struct FileJoinTag {
	App
}

pub struct FileJoinTagRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &FileJoinTagRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.file_join_tag'
			summary:     '文件标签关联'
			description: '本地文件与标签的关联关系。'
			parent:      'fms'
		},
	]
}
