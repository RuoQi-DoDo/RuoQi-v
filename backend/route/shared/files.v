module shared

import route.runtime { AliasApp, register_routes_shared }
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
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'fms'
		summary:     '文件服务'
		description: '文件、云文件、标签和存储提供商的共享只读查询。'
	})

	register_routes_shared[CloudFileRead](mut app, mut &CloudFileRead{}, '/fms/cloudfile',
		mut ctx)
	register_routes_shared[CloudFileTagRead](mut app, mut &CloudFileTagRead{}, '/fms/cloudtag',
		mut ctx)
	register_routes_shared[CloudFileJoinTagRead](mut app, mut &CloudFileJoinTagRead{},
		'/fms/cloudfile_tag', mut ctx)
	register_routes_shared[FileRead](mut app, mut &FileRead{}, '/fms/file', mut ctx)
	register_routes_shared[FileTagRead](mut app, mut &FileTagRead{}, '/fms/tag', mut ctx)
	register_routes_shared[FileJoinTagRead](mut app, mut &FileJoinTagRead{}, '/fms/file_tag',
		mut ctx)
	register_routes_shared[StorageProviderRead](mut app, mut &StorageProviderRead{},
		'/fms/provider', mut ctx)
}
