module system

import route.runtime { AliasApp, register_routes_platform }
import log
import veb
import model { Context }
import service.job_api.task { Task }
import service.job_api.tasklog { TaskLog }

// =============================================================================
// 定时任务 路由注册
//
// 系统定时任务的 CRUD 和日志查询
// 全使用 register_routes_platform（管理端接口）
// =============================================================================

pub fn routes_platform_system_jobs(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.register_openapi_tag_group(veb.OpenApiTagGroup{
		name:        'job'
		summary:     '定时任务'
		description: '定时任务配置与执行日志。'
	})

	// Task management
	register_routes_platform[Task](mut app, mut &Task{}, '/job/task', mut ctx)

	// Task log management
	register_routes_platform[TaskLog](mut app, mut &TaskLog{}, '/job/tasklog', mut ctx)
}
