module shared

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.fms_api.cloud_file { CloudFileRead }
import service.fms_api.cloud_file_join_tag { CloudFileJoinTagRead }
import service.fms_api.cloud_file_tag { CloudFileTagRead }
import service.fms_api.file { FileRead }
import service.fms_api.file_join_tag { FileJoinTagRead }
import service.fms_api.file_tag { FileTagRead }
import service.fms_api.storage_provider { StorageProviderRead }

// =============================================================================
// 文件运行时只读入口。管理写入口由 platform/system/files.v 提供。
// =============================================================================

pub fn routes_shared_files(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	app.register_routes_shared[CloudFileRead](mut &CloudFileRead{}, '/fms/cloudfile', mut ctx)
	app.register_routes_shared[CloudFileTagRead](mut &CloudFileTagRead{}, '/fms/cloudtag', mut ctx)
	app.register_routes_shared[CloudFileJoinTagRead](mut &CloudFileJoinTagRead{}, '/fms/cloudfile_tag',
		mut ctx)
	app.register_routes_shared[FileRead](mut &FileRead{}, '/fms/file', mut ctx)
	app.register_routes_shared[FileTagRead](mut &FileTagRead{}, '/fms/tag', mut ctx)
	app.register_routes_shared[FileJoinTagRead](mut &FileJoinTagRead{}, '/fms/file_tag', mut ctx)
	app.register_routes_shared[StorageProviderRead](mut &StorageProviderRead{}, '/fms/provider',
		mut ctx)
}

pub fn openapi_tags_shared_files() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'fms'
			summary:     '文件服务'
			description: '文件、云文件、标签和存储提供商的共享只读查询。'
		},
		veb.OpenApiTagConfig{
			name:        'fms.cloud_file'
			summary:     '云文件'
			description: '云文件资源维护。'
			parent:      'fms'
			controllers: [typeof(CloudFileRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'fms.cloud_file_tag'
			summary:     '云文件标签'
			description: '云文件标签维护。'
			parent:      'fms'
			controllers: [typeof(CloudFileTagRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'fms.cloud_file_join_tag'
			summary:     '云文件标签关联'
			description: '云文件与标签的关联关系。'
			parent:      'fms'
			controllers: [typeof(CloudFileJoinTagRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'fms.file'
			summary:     '文件'
			description: '本地文件资源维护。'
			parent:      'fms'
			controllers: [typeof(FileRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'fms.file_tag'
			summary:     '文件标签'
			description: '本地文件标签维护。'
			parent:      'fms'
			controllers: [typeof(FileTagRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'fms.file_join_tag'
			summary:     '文件标签关联'
			description: '本地文件与标签的关联关系。'
			parent:      'fms'
			controllers: [typeof(FileJoinTagRead{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'fms.storage_provider'
			summary:     '存储提供商'
			description: '对象存储和本地存储提供商配置。'
			parent:      'fms'
			controllers: [typeof(StorageProviderRead{}).name.trim_left('&')]
		},
	]
}
