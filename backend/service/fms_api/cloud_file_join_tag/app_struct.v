module cloud_file_join_tag

import model { App }
import veb

@[veb.OpenApiControllerTag('platform.system.files.cloud_file_join_tag', '云文件标签关联', 'platform.system.files')]
pub struct CloudFileJoinTag {
	App
}

pub struct CloudFileJoinTagRead {
	App
}

@[veb.OpenApiTagProvider]
fn (app &CloudFileJoinTagRead) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms.cloud_file_join_tag'
			summary:     '云文件标签关联'
			description: '云文件与标签的关联关系。'
			parent:      'fms'
		},
	]
}
