module route

import json2
import net.http
import os
import veb
import model { Context }
import route.runtime { AliasApp, setup_openapi_document }
import route.platform.system as platform_system_routes
import service.fms_api.cloud_file { FmsCloudFileData }
import service.pay_api.demo_order { PayDemoOrderData }

fn openapi_test_at(value json2.Any, keys ...string) json2.Any {
	mut current := value
	for key in keys {
		current = current.as_map()[key] or { return json2.Any(json2.Null{}) }
	}
	return current
}

fn openapi_test_path_matches_prefix(path string, prefix string) bool {
	return path == prefix || path.starts_with('${prefix}/')
}

fn test_nested_data_schemas_include_field_descriptions() {
	mut doc := veb.new_openapi(title: 'Nested schema test')!
	_ = doc.schema[PayDemoOrderData]()
	_ = doc.schema[FmsCloudFileData]()

	raw := json2.decode[json2.Any](doc.json(false)!)!
	assert openapi_test_at(raw, 'components', 'schemas', 'demo_order.PayDemoOrderData',
		'properties', 'spuName', 'description').str() == '商品 SPU 名称'
	assert openapi_test_at(raw, 'components', 'schemas', 'cloud_file.FmsCloudFileData',
		'properties', 'url', 'description').str() == '云文件资源地址'
}

fn test_runtime_openapi_uses_registered_routes() {
	mut app := &AliasApp{}
	mut ctx := &Context{
		dbpool: unsafe { nil }
		config: unsafe { nil }
		locale: unsafe { nil }
	}
	setup_conditional_routes(mut app, mut ctx)
	setup_openapi_document(mut app)!

	raw := json2.decode[json2.Any](app.openapi_document.json(false)!)!
	assert openapi_test_at(raw, 'openapi').str() == '3.2.0'
	assert openapi_test_at(raw, 'info', 'title').str() == 'RuoQi-v API'

	currency_create := openapi_test_at(raw, 'paths', '/platform/system/base/currency/create', 'post')
	assert openapi_test_at(currency_create, 'tags').as_array().map(it.str()) == [
		'platform.system.base.currency',
	]
	assert openapi_test_at(currency_create, 'summary').str() == '创建基础货币，写入 ISO 代码、名称、汇率和启用状态'
	assert openapi_test_at(currency_create, 'description').str() == '创建基础货币，写入 ISO 代码、名称、汇率和启用状态。'
	assert openapi_test_at(currency_create, 'security').as_array().len == 2
	assert openapi_test_at(currency_create, 'responses').as_map().keys() == ['200']
	assert openapi_test_at(currency_create, 'responses', '200', 'description').str() == '业务响应。即使业务处理失败，状态码也为 200，并通过非零业务码表示错误。'
	assert openapi_test_at(currency_create, 'requestBody', 'content', 'application/json',
		'schema', '$ref').str() == '#/components/schemas/currency.CreateCurrencyReq'
	assert openapi_test_at(currency_create, 'responses', '200', 'content',
		'application/json', 'schema', 'properties', 'data', '$ref').str() == '#/components/schemas/dto.MsgResp'
	shared_currency := openapi_test_at(raw, 'paths', '/base/currency/all', 'get')
	assert openapi_test_at(shared_currency, 'tags').as_array().map(it.str()) == ['base.currency']
	assert openapi_test_at(shared_currency, 'security').as_array().len == 0
	assert openapi_test_at(shared_currency, 'requestBody', 'content', 'application/json',
		'schema', '$ref').str() == '#/components/schemas/currency.CurrencyListReq'
	assert openapi_test_at(shared_currency, 'responses', '200', 'content',
		'application/json', 'schema', 'properties', 'data', '$ref').str() == '#/components/schemas/currency.CurrencyListResp'

	email_log_delete := openapi_test_at(raw, 'paths',
		'/platform/system/messaging/email-logs/delete', 'post')
	assert openapi_test_at(email_log_delete, 'requestBody', 'content', 'application/json',
		'schema', '$ref').str() == '#/components/schemas/dto.DeleteIdsReq'
	assert openapi_test_at(email_log_delete, 'responses', '200', 'content',
		'application/json', 'schema', 'properties', 'data', '$ref').str() == '#/components/schemas/dto.MsgResp'

	platform_team_add := openapi_test_at(raw, 'paths', '/platform/teams/add_member', 'post')
	assert openapi_test_at(platform_team_add, 'requestBody', 'content', 'application/json',
		'schema', '$ref').str() == '#/components/schemas/team_core.AddMemberReq'
	assert openapi_test_at(platform_team_add, 'responses', '200', 'content',
		'application/json', 'schema', 'properties', 'data', '$ref').str() == '#/components/schemas/team_core.AddMemberResp'

	utc_read := openapi_test_at(raw, 'paths', '/base/utc/all', 'get')
	assert 'requestBody' !in utc_read.as_map()
	assert openapi_test_at(utc_read, 'responses', '200', 'content', 'application/json',
		'schema', 'properties', 'data', '$ref').str() == '#/components/schemas/utc.UtcListResp'
	timezone_read := openapi_test_at(raw, 'paths', '/base/timezone/all', 'get')
	assert openapi_test_at(timezone_read, 'tags').as_array().map(it.str()) == ['base.timezone']
	assert openapi_test_at(timezone_read, 'security').as_array().len == 0
	assert openapi_test_at(timezone_read, 'responses', '200', 'content', 'application/json',
		'schema', 'properties', 'data', '$ref').str() == '#/components/schemas/timezone.TimeZoneListResp'
	timezone_sync := openapi_test_at(raw, 'paths', '/platform/system/base/timezone/sync', 'post')
	assert openapi_test_at(timezone_sync, 'tags').as_array().map(it.str()) == [
		'platform.system.base.timezone',
	]
	assert openapi_test_at(timezone_sync, 'security').as_array().len == 2
	assert openapi_test_at(timezone_sync, 'requestBody', 'content', 'application/json',
		'schema', '$ref').str() == '#/components/schemas/timezone.SyncTimeZoneReq'

	menu_list := openapi_test_at(raw, 'paths', '/platform/system/menus/find_menu_all', 'post')
	assert openapi_test_at(menu_list, 'summary').str() == '查询菜单列表'

	user_create := openapi_test_at(raw, 'paths', '/platform/system/users/create_user', 'post')
	assert openapi_test_at(user_create, 'tags').as_array().map(it.str()) == ['platform.system.users']
	assert openapi_test_at(user_create, 'description').str() == '创建用户账号。'
	assert openapi_test_at(user_create, 'security').as_array().len == 2
	assert 'bearerAuth' in openapi_test_at(raw, 'components', 'securitySchemes').as_map()
	assert 'accessKeyAuth' in openapi_test_at(raw, 'components', 'securitySchemes').as_map()

	grouped_tags := {
		'/platform/teams/create_team':                           'platform.team'
		'/platform/system/roles/create_role':                    'platform.system.permissions.role'
		'/business/tenants/teams/core/create_team':              'business.team.core'
		'/business/tenants/teams/departments/create_department': 'business.team.department'
		'/business/tenants/teams/positions/create_position':     'business.team.position'
		'/platform/system/files/cloud-files/create':             'platform.system.files.cloud_file'
		'/platform/system/files/cloud-tags/create':              'platform.system.files.cloud_file_tag'
		'/platform/system/files/cloud-file-tags/create':         'platform.system.files.cloud_file_join_tag'
		'/platform/system/files/local-files/create':             'platform.system.files.file'
		'/platform/system/files/tags/create':                    'platform.system.files.file_tag'
		'/platform/system/files/file-tags/create':               'platform.system.files.file_join_tag'
		'/platform/system/files/providers/create':               'platform.system.files.storage_provider'
		'/platform/system/payments/orders/create':               'platform.system.payments.order'
		'/platform/system/payments/order-extensions/create':     'platform.system.payments.order_extension'
		'/platform/system/payments/refunds/create':              'platform.system.payments.refund'
		'/platform/system/payments/demo-orders/create':          'platform.system.payments.demo_order'
	}
	for path, expected_tag in grouped_tags {
		operation := openapi_test_at(raw, 'paths', path, 'post')
		assert openapi_test_at(operation, 'tags').as_array().map(it.str()) == [expected_tag]
	}
	business_contexts := openapi_test_at(raw, 'paths', '/business/contexts', 'get')
	assert openapi_test_at(business_contexts, 'tags').as_array().map(it.str()) == [
		'business.tenant.portal',
	]
	shared_cloud_file := openapi_test_at(raw, 'paths', '/fms/cloudfile/all', 'get')
	assert openapi_test_at(shared_cloud_file, 'tags').as_array().map(it.str()) == ['fms.cloud_file']
	assert openapi_test_at(shared_cloud_file, 'security').as_array().len == 2
	shared_pay_order := openapi_test_at(raw, 'paths', '/pay/order/all', 'get')
	assert openapi_test_at(shared_pay_order, 'tags').as_array().map(it.str()) == ['pay.order']
	assert openapi_test_at(shared_pay_order, 'security').as_array().len == 2

	tags := openapi_test_at(raw, 'tags').as_array()
	tag_names := tags.map(openapi_test_at(it, 'name').str())
	assert tag_names.index('base') < tag_names.index('base.currency')
	assert tag_names.index('iam') < tag_names.index('iam.authentication')
	assert tag_names.index('business') < tag_names.index('business.team')
	assert tag_names.index('business.tenant') < tag_names.index('business.tenant.portal')
	assert tag_names.index('platform') < tag_names.index('platform.team')
	assert tag_names.index('platform') < tag_names.index('platform.system')
	assert tag_names.index('platform.system') < tag_names.index('platform.system.users')
	assert tag_names.index('platform.system') < tag_names.index('platform.system.permissions')
	assert tag_names.index('platform.system.permissions') < tag_names.index('platform.system.permissions.role')
	assert tag_names.index('platform.system') < tag_names.index('platform.system.base')
	assert tag_names.index('platform.system') < tag_names.index('platform.system.files')
	assert tag_names.index('platform.system') < tag_names.index('platform.system.payments')
	assert tag_names.index('platform.system.base') < tag_names.index('platform.system.base.currency')
	assert tag_names.index('fms') < tag_names.index('fms.file')
	currency_tag := tags.filter(openapi_test_at(it, 'name').str() == 'base.currency')[0]
	assert openapi_test_at(currency_tag, 'parent').str() == 'base'
	assert openapi_test_at(currency_tag, 'summary').str() == '货币'
	assert openapi_test_at(currency_tag, 'description').str() == '基础货币资料查询。'
	assert openapi_test_at(currency_tag, 'kind').str() == 'nav'
	timezone_tag := tags.filter(openapi_test_at(it, 'name').str() == 'base.timezone')[0]
	assert openapi_test_at(timezone_tag, 'parent').str() == 'base'
	assert openapi_test_at(timezone_tag, 'kind').str() == 'nav'
	business_team_tag := tags.filter(openapi_test_at(it, 'name').str() == 'business.team')[0]
	assert openapi_test_at(business_team_tag, 'parent').str() == 'business'
	platform_team_tag := tags.filter(openapi_test_at(it, 'name').str() == 'platform.team')[0]
	assert openapi_test_at(platform_team_tag, 'parent').str() == 'platform'
	system_docs_tag := tags.filter(openapi_test_at(it, 'name').str() == 'system.docs')[0]
	assert openapi_test_at(system_docs_tag, 'description').str() == 'API 文档、健康入口和本地化辅助接口。'

	// The /openapi.json endpoint is itself captured from the dispatcher.
	assert '/static/openapi.json' in openapi_test_at(raw, 'paths').as_map()
	assert openapi_test_at(raw, 'paths', '/static/openapi.json', 'get',
		'tags').as_array().map(it.str()) == ['system.docs']

	mut missing_tag_controllers := []string{}
	mut service_operations := 0
	mut documented_requests := 0
	for route in veb.route_info[AliasApp, Context](app)! {
		for method in route.methods {
			operation := openapi_test_at(raw, 'paths', route.path, method.str().to_lower())
			operation_tags := openapi_test_at(operation, 'tags').as_array()
			assert operation_tags.len == 1
			if operation_tags[0].str() == route.controller && route.controller !in missing_tag_controllers {
				missing_tag_controllers << route.controller
			}
			summary := openapi_test_at(operation, 'summary').str()
			assert summary != '', 'missing OpenAPI summary for ${route.controller}.${route.name} ${method}'
			assert !summary.contains('_handler'), 'OpenAPI summary exposes handler name: ${summary}'
			assert openapi_test_at(operation, 'description').str() != ''
			assert openapi_test_at(operation, 'security').as_array().len in [0, 2]
			if !route.controller.ends_with('AliasApp')
				&& !route.controller.ends_with('BaseMcp') {
				service_operations++
				if 'requestBody' in operation.as_map() {
					documented_requests++
				}
				response_200 := openapi_test_at(operation, 'responses', '200').as_map()
				assert 'content' in response_200, 'missing response schema for ${route.controller}.${route.name} ${method}'
				assert 'application/json' in openapi_test_at(operation, 'responses', '200',
					'content').as_map()
			}
		}
	}
	assert missing_tag_controllers.len == 0, 'missing declarative OpenAPI tags for controllers: ${missing_tag_controllers}'
	assert service_operations == 247
	assert documented_requests == 216

	for viewer_url in ['/static/rapidoc', '/static/redoc', '/static/sleapidoc', '/static/scalar'] {
		for surface in ['all', 'business', 'shared', 'platform', 'internal'] {
			query := if surface == 'all' { '' } else { '?surface=${surface}' }
			viewer_response := veb.render_request[AliasApp, Context](mut app, http.Request{
				url: '${viewer_url}${query}'
			})!
			assert viewer_response.return_type == .file
		}
	}
	for viewer_file in ['rapidoc.html', 'redoc.html', 'stoplight_elements.html', 'scalar.html'] {
		viewer_html := os.read_file(os.join_path('static', 'openapi', viewer_file))!
		assert viewer_html.contains('/static/openapi/business.json')
	}
	index_html := os.read_file(os.join_path('static', 'index.html'))!
	assert index_html.contains('/static/scalar?surface=business')
	assert index_html.contains('/static/scalar?surface=platform')
	assert index_html.contains('/static/rapidoc?surface=business')
	assert index_html.contains('/static/rapidoc?surface=platform')
	scalar_html := os.read_file(os.join_path('static', 'openapi', 'scalar.html'))!
	assert scalar_html.contains('/static/openapi/vendor/scalar-api-reference-1.88.1.js')
	assert !scalar_html.contains('cdn.jsdelivr.net')
	scalar_script := veb.render_request[AliasApp, Context](mut app, http.Request{
		url: '/static/openapi/vendor/scalar-api-reference-1.88.1.js'
	})!
	assert scalar_script.return_type == .file
	assert scalar_script.res.header.get(.cache_control) or { '' } == 'public, max-age=31536000, immutable'
	response := veb.render_request[AliasApp, Context](mut app, http.Request{
		url: '/static/openapi.json'
	})!
	assert response.res.header.get(.cache_control) or { '' } == 'no-store'
	served := json2.decode[json2.Any](response.res.body)!
	assert openapi_test_at(served, 'openapi').str() == '3.2.0'

	surface_paths := {
		'platform': ['/platform/teams/create_team', '/job/task/create']
		'business': ['/business/contexts', '/business/tenants/teams/core/create_team',
			'/base/currency/all', '/iam/auth/login_by_account', '/fms/cloudfile/all', '/pay/order/all']
		'shared':   ['/base/currency/all', '/iam/auth/login_by_account', '/fms/cloudfile/all',
			'/pay/order/all']
		// Internal routes are compiled only into the db/mcp service variants.
		'internal': []string{}
	}
	for surface, expected_paths in surface_paths {
		surface_response := veb.render_request[AliasApp, Context](mut app, http.Request{
			url: '/static/openapi/${surface}.json'
		})!
		assert surface_response.res.header.get(.cache_control) or { '' } == 'no-store'
		surface_doc := json2.decode[json2.Any](surface_response.res.body)!
		assert openapi_test_at(surface_doc, 'openapi').str() == '3.2.0'
		assert openapi_test_at(surface_doc, 'x-route-surface').str() == surface
		surface_doc_paths := openapi_test_at(surface_doc, 'paths').as_map()
		for expected_path in expected_paths {
			assert expected_path in surface_doc_paths, '${surface} document is missing ${expected_path}'
		}
		if surface == 'internal' {
			assert surface_doc_paths.len == 0
		}
		for path in surface_doc_paths.keys() {
			match surface {
				'platform' {
					assert openapi_test_path_matches_prefix(path, '/platform')
						|| openapi_test_path_matches_prefix(path, '/job')
				}
				'business' {
					assert openapi_test_path_matches_prefix(path, '/business')
						|| openapi_test_path_matches_prefix(path, '/base')
						|| openapi_test_path_matches_prefix(path, '/iam')
						|| openapi_test_path_matches_prefix(path, '/fms')
						|| openapi_test_path_matches_prefix(path, '/msg')
						|| openapi_test_path_matches_prefix(path, '/pay')
				}
				'shared' {
					assert openapi_test_path_matches_prefix(path, '/base')
						|| openapi_test_path_matches_prefix(path, '/iam')
						|| openapi_test_path_matches_prefix(path, '/fms')
						|| openapi_test_path_matches_prefix(path, '/msg')
						|| openapi_test_path_matches_prefix(path, '/pay')
				}
				'internal' {
					assert openapi_test_path_matches_prefix(path, '/database')
						|| openapi_test_path_matches_prefix(path, '/mcp')
				}
				else {}
			}
		}
	}
	platform_response := veb.render_request[AliasApp, Context](mut app, http.Request{
		url: '/static/openapi/platform.json'
	})!
	platform_paths := openapi_test_at(json2.decode[json2.Any](platform_response.res.body)!,
		'paths').as_map()
	assert '/business/contexts' !in platform_paths

	not_found := veb.render_request[AliasApp, Context](mut app, http.Request{
		url: '/sys_api/admin/'
	})!
	assert not_found.res.status() == .not_found
	assert not_found.res.body.contains('页面不存在')

	forbidden := veb.render_request[AliasApp, Context](mut app, http.Request{
		url: '/static/403'
	})!
	assert forbidden.res.status() == .forbidden

	internal_error := veb.render_request[AliasApp, Context](mut app, http.Request{
		url: '/static/500'
	})!
	assert internal_error.res.status() == .internal_server_error
}

fn test_runtime_openapi_collects_tags_from_registered_routes_only() {
	mut app := &AliasApp{}
	mut ctx := &Context{
		dbpool: unsafe { nil }
		config: unsafe { nil }
		locale: unsafe { nil }
	}
	platform_system_routes.routes_platform_system_jobs(mut app, mut ctx)
	setup_openapi_document(mut app)!

	raw := json2.decode[json2.Any](app.openapi_document.json(false)!)!
	paths := openapi_test_at(raw, 'paths').as_map()
	assert '/job/task/create' in paths
	assert '/iam/auth/login_by_account' !in paths
	assert '/platform/system/users/create_user' !in paths

	mut tag_names := openapi_test_at(raw, 'tags').as_array().map(openapi_test_at(it, 'name').str())
	tag_names.sort()
	assert tag_names == ['job', 'job.task', 'job.task_log', 'system', 'system.docs']
}
