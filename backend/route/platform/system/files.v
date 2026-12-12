module system

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import service.fms_api.cloud_file { CloudFile }
import service.fms_api.cloud_file_join_tag { CloudFileJoinTag }
import service.fms_api.cloud_file_tag { CloudFileTag }
import service.fms_api.file { File }
import service.fms_api.file_join_tag { FileJoinTag }
import service.fms_api.file_tag { FileTag }
import service.fms_api.storage_provider { StorageProvider }

// 平台文件记录、标签和存储配置管理入口。
pub fn routes_platform_system_files(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_routes_platform[CloudFile](mut &CloudFile{},
		'/platform/system/files/cloud-files', mut ctx)
	app.register_routes_platform[CloudFileTag](mut &CloudFileTag{},
		'/platform/system/files/cloud-tags', mut ctx)
	app.register_routes_platform[CloudFileJoinTag](mut &CloudFileJoinTag{},
		'/platform/system/files/cloud-file-tags', mut ctx)
	app.register_routes_platform[File](mut &File{}, '/platform/system/files/local-files', mut ctx)
	app.register_routes_platform[FileTag](mut &FileTag{}, '/platform/system/files/tags', mut ctx)
	app.register_routes_platform[FileJoinTag](mut &FileJoinTag{},
		'/platform/system/files/file-tags', mut ctx)
	app.register_routes_platform[StorageProvider](mut &StorageProvider{},
		'/platform/system/files/providers', mut ctx)
}

pub fn openapi_tags_platform_system_files() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'platform.system.files'
			summary:     '文件管理'
			description: '平台维护文件记录、标签和存储提供商。'
			parent:      'platform.system'
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.cloud_file'
			summary:     '云文件'
			parent:      'platform.system.files'
			controllers: [typeof(CloudFile{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.cloud_file_tag'
			summary:     '云文件标签'
			parent:      'platform.system.files'
			controllers: [typeof(CloudFileTag{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.cloud_file_join_tag'
			summary:     '云文件标签关联'
			parent:      'platform.system.files'
			controllers: [typeof(CloudFileJoinTag{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.file'
			summary:     '本地文件'
			parent:      'platform.system.files'
			controllers: [typeof(File{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.file_tag'
			summary:     '文件标签'
			parent:      'platform.system.files'
			controllers: [typeof(FileTag{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.file_join_tag'
			summary:     '文件标签关联'
			parent:      'platform.system.files'
			controllers: [typeof(FileJoinTag{}).name.trim_left('&')]
		},
		veb.OpenApiTagConfig{
			name:        'platform.system.files.storage_provider'
			summary:     '存储提供商'
			parent:      'platform.system.files'
			controllers: [typeof(StorageProvider{}).name.trim_left('&')]
		},
	]
}
