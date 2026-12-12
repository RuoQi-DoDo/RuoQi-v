module route

import log
import model { Context }
import route.runtime { AliasApp }
import route.platform as platform_routes
import route.platform.system as platform_system_routes
import route.shared as shared_routes
import route.business as business_routes
import route.internal as internal_routes

// 根据条件编译，选择运行的服务（微服务拆分部署用 `v -d <flag>`）
//
// 使用 $else $if 链式条件，确保每个编译标志只命中一个分支，避免路由重复注册。
//
// | 编译标志 | 服务                      | 路由组                                                |
// | -------- | ------------------------- | ----------------------------------------------------- |
// | fms      | 文件服务                  | fms                                                   |
// | iam      | 核心服务（身份/团队）     | shared iam、business team                         |
// | job      | 任务服务                  | platform system jobs                                  |
// | mcms     | 消息服务                  | shared sender、platform messaging                     |
// | pay      | 支付服务                  | pay                                                   |
// | tenant   | 租户服务                  | business tenant                                       |
// | platform | 平台服务（Sys）           | platform iam、system、team                            |
// | mcp      | 基础资料服务              | shared base、internal mcp                             |
// | db       | 数据库初始化              | internal database                                     |
// | 无标志   | 单体（默认，All）         | shared、platform、business                             |
pub fn setup_conditional_routes(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	$if fms ? {
		// 文件服务：/fms
		log.warn('routes_ifdef - Fms')
		shared_routes.routes_shared_files(mut app, mut ctx)
	} $else $if iam ? {
		// 核心服务：共享 IAM + /business/tenants/teams 租户团队
		log.warn('routes_ifdef - Core')
		shared_routes.routes_shared_iam(mut app, mut ctx)
		business_routes.routes_business_team(mut app, mut ctx)
	} $else $if job ? {
		// 任务服务：/job
		log.warn('routes_ifdef - Job')
		platform_system_routes.routes_platform_system_jobs(mut app, mut ctx)
	} $else $if mcms ? {
		// 消息服务：/msg
		log.warn('routes_ifdef - Mcms')
		platform_system_routes.routes_platform_system_messaging(mut app, mut ctx)
		shared_routes.routes_shared_messaging(mut app, mut ctx)
	} $else $if pay ? {
		// 支付服务：/pay
		log.warn('routes_ifdef - Pay')
		shared_routes.routes_shared_payments(mut app, mut ctx)
	} $else $if tenant ? {
		// Business 租户工作台：/business/tenants 和 /business/contexts
		log.warn('routes_ifdef - Tenant')
		business_routes.routes_business_tenant(mut app, mut ctx)
	} $else $if platform ? {
		// Platform：平台 IAM、系统管理、Platform Team
		log.warn('routes_ifdef - Sys')
		register_platform_system_routes(mut app, mut ctx)
		platform_routes.routes_platform_team(mut app, mut ctx)
	} $else $if mcp ? {
		// 共享基础资料 + MCP 支撑
		log.warn('routes_ifdef - Mcp')
		shared_routes.routes_shared_base(mut app, mut ctx)
		internal_routes.routes_internal_mcp(mut app, mut ctx)
	} $else $if db ? {
		// 数据库初始化服务：/database
		log.warn('routes_ifdef - DB')
		internal_routes.routes_internal_database(mut app, mut ctx)
	} $else {
		// 单体：全部路由（开发/单实例部署）
		log.warn('routes_ifdef - All')
		shared_routes.routes_shared_base(mut app, mut ctx)
		shared_routes.routes_shared_iam(mut app, mut ctx)
		shared_routes.routes_shared_files(mut app, mut ctx)
		shared_routes.routes_shared_messaging(mut app, mut ctx)
		shared_routes.routes_shared_payments(mut app, mut ctx)
		register_platform_system_routes(mut app, mut ctx)
		platform_routes.routes_platform_team(mut app, mut ctx)
		business_routes.routes_business_team(mut app, mut ctx)
		business_routes.routes_business_tenant(mut app, mut ctx)
	}
}

fn register_platform_system_routes(mut app AliasApp, mut ctx Context) {
	platform_system_routes.routes_platform_system_users(mut app, mut ctx)
	platform_system_routes.routes_platform_system_permissions(mut app, mut ctx)
	platform_system_routes.routes_platform_system_menus(mut app, mut ctx)
	platform_system_routes.routes_platform_system_settings(mut app, mut ctx)
	platform_system_routes.routes_platform_system_apis(mut app, mut ctx)
	platform_system_routes.routes_platform_system_dictionary(mut app, mut ctx)
	platform_system_routes.routes_platform_system_base(mut app, mut ctx)
	platform_system_routes.routes_platform_system_files(mut app, mut ctx)
	platform_system_routes.routes_platform_system_jobs(mut app, mut ctx)
	platform_system_routes.routes_platform_system_messaging(mut app, mut ctx)
	platform_system_routes.routes_platform_system_payments(mut app, mut ctx)
}
