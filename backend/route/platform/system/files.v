module system

import route.runtime { AliasApp, register_routes_platform }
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
	register_platform_system_openapi_groups(mut app)
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'platform.system.files'
		summary:     '文件管理'
		description: '平台维护文件记录、标签和存储提供商。'
		parent:      'platform.system'
	})
	register_routes_platform[CloudFile](mut app, mut &CloudFile{},
		'/platform/system/files/cloud-files', mut ctx)
	register_routes_platform[CloudFileTag](mut app, mut &CloudFileTag{},
		'/platform/system/files/cloud-tags', mut ctx)
	register_routes_platform[CloudFileJoinTag](mut app, mut &CloudFileJoinTag{},
		'/platform/system/files/cloud-file-tags', mut ctx)
	register_routes_platform[File](mut app, mut &File{}, '/platform/system/files/local-files',
		mut ctx)
	register_routes_platform[FileTag](mut app, mut &FileTag{}, '/platform/system/files/tags',
		mut ctx)
	register_routes_platform[FileJoinTag](mut app, mut &FileJoinTag{},
		'/platform/system/files/file-tags', mut ctx)
	register_routes_platform[StorageProvider](mut app, mut &StorageProvider{},
		'/platform/system/files/providers', mut ctx)
}
