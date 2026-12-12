module internal

import route.runtime { AliasApp }
import log
import veb
import model { Context }
import middleware
import service.db_api { Database }

pub fn routes_internal_database(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	// 方式一: 直接使用中间件，适合对单个控制器单独使用中间件
	mut db_app := &Database{}
	app.openapi_controller_groups[typeof(db_app).name.trim_left('&')] = 'internal'
	app.openapi_controller_security[typeof(db_app).name.trim_left('&')] = []map[string][]string{}
	db_app.use(handler: middleware.cores_middleware)
	db_app.use(handler: middleware.logger_middleware)
	db_app.use(middleware.config_middle(ctx.config, ctx.jwt_alg, ctx.verification_tokens))
	db_app.use(middleware.db_middleware(ctx.dbpool))
	app.register_controller[Database, Context]('/database', mut db_app) or { log.error('${err}') }
}

pub fn openapi_tags_internal_database() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'system.database'
			summary:     '数据库维护'
			description: '数据库初始化与维护接口。'
			parent:      'system'
			controllers: [typeof(Database{}).name.trim_left('&')]
		},
	]
}
