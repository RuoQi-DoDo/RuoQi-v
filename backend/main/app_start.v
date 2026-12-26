module main

import os
import veb
import log
import time
import model { Context }
import middleware
import config
import locale
import common.auth.access_token
import common.reqid
import common.auth.verification
import route
import route.runtime { AliasApp, request_shutdown, setup_openapi_document }

fn serve_http(mut app AliasApp, port int, request_timeout int) {
	veb.run_at[AliasApp, Context](mut app,
		host:               ''
		port:               port
		family:             .ip6
		timeout_in_seconds: request_timeout
	) or { panic(err) }
}

fn serve_until_shutdown(mut app AliasApp, web config.WebConf) {
	server_thread := spawn serve_http(mut app, web.port, web.request_timeout)

	// 等待 Ctrl+C 或 SIGTERM，再执行 veb 的优雅关闭。
	_ := <-app.shutdown_signal

	log.info('shutting down web server gracefully...')
	shutdown_veb_server(app, web.shutdown_timeout) or { log.error('${err}') }
	server_thread.wait()
	log.info('graceful shutdown complete')
}

fn setup_app_middleware(mut app AliasApp, ctx &Context, registry &reqid.Registry, jwt_algorithm access_token.JwtAlgorithm, verification_service &verification.Service) {
	app.use(middleware.request_id_middleware(registry)) // 请求 id，必须最先执行
	app.use(middleware.cores_middleware_generic()) // 跨域中间件
	app.use(middleware.logger_middleware_generic())
	app.use(middleware.config_middle(ctx.config, jwt_algorithm, verification_service))
	// app.use(middleware.db_middleware(ctx.cache_pool))
	app.use(middleware.db_middleware(ctx.dbpool))
	app.use(middleware.locale_middleware(ctx.locale))
	app.use(veb.encode_auto[Context]())
}

fn shutdown_veb_server(app &AliasApp, timeout_seconds int) ! {
	server := app.server
	if server == unsafe { nil } {
		return error('veb server was not initialized')
	}
	server.shutdown(timeout: timeout_seconds * time.second)!
}

pub fn new_app(registry &reqid.Registry) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	// 1. 加载配置，后续依赖都从同一份配置对象读取。
	log.debug('init_config_loader()')
	mut loader := config.new_config_loader()
	doc := loader.get_config() or { panic('Failed to load config: ${err}') }

	// JWT 算法在启动时构造并校验，请求路径仅复用抽象接口。
	jwt_algorithm := access_token.new_jwt_algorithm_from_files(doc.crypt.jwt_algorithm,
		doc.crypt.effective_jwt_private_key_file(),
		doc.crypt.effective_jwt_public_key_file()) or {
		panic('Failed to initialize JWT signing algorithm: ${err}')
	}
	verification_service := verification.new_service() or {
		panic('Failed to initialize verification token service: ${err}')
	}

	// 2. 初始化国际化资源。
	locale_app := locale.new_locale('./etc/locales', 'zh') or { return }

	// 3. 初始化数据库连接池；函数退出时关闭连接池。
	log.debug('init_db_pool()')
	mut conn_db := middleware.init_db_pool(doc) or {
		log.warn('db_pool 初始化失败: ${err}')
		return
	}
	defer {
		conn_db.close()
	}

	// 3b. 构建内置 base MCP 服务；不单独监听端口，直接挂到 /mcp 路由进程内分发。
	mcp_server := new_base_mcp_server(conn_db) or {
		log.warn('base_mcp: server unavailable, /mcp will return 503')
		unsafe { nil }
	}

	// 4. 初始化缓存连接池。
	// Redis 暂不使用，以下初始化已注释掉，直接跳过。
	// log.debug('init_cache_pool()')
	// mut conn_cache := middleware.init_cache_pool(doc) or {
	// 	log.warn('cache_pool 初始化失败: ${err}')
	// 	return
	// }

	// 5. 创建 veb 应用实例，并注册系统关闭信号。
	mut app := &AliasApp{
		started:         chan bool{cap: 1}
		shutdown_signal: chan bool{cap: 1}
		mcp_server:      mcp_server
	}
	os.signal_opt(.int, fn [app] (_ os.Signal) {
		request_shutdown(app)
	}) or { panic(err) }
	os.signal_opt(.term, fn [app] (_ os.Signal) {
		request_shutdown(app)
	}) or { panic(err) }

	// 6. 构造全局请求上下文，供中间件和路由共享基础依赖。
	mut ctx := &Context{
		// cache_pool: conn_cache // Redis 暂不使用
		dbpool:              conn_db
		config:              doc
		jwt_alg:             jwt_algorithm
		verification_tokens: verification_service
		locale:              locale_app
	}

	// 7. 注册全局中间件，仅作用于非子路由。
	setup_app_middleware(mut app, ctx, registry, jwt_algorithm, verification_service)

	// 8. 注册按条件启用的子路由控制器。
	route.setup_conditional_routes(mut app, mut ctx)

	// 9. 从刚刚注册的真实路由表构建 OpenAPI，避免文档和 dispatcher 漂移。
	setup_openapi_document(mut app) or {
		panic('Failed to build OpenAPI document: ${err}')
	}

	// 10. 启动 HTTP 服务，并阻塞等待 Ctrl+C 或 SIGTERM 后优雅关闭。
	serve_until_shutdown(mut app, doc.web)
}
