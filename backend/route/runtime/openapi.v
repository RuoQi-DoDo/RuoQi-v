module runtime

import json2
import veb
import common.api
import model { Context }

// OpenApiSurface describes one independently published view of the complete
// route document.
struct OpenApiSurface {
	name   string
	label  string
	groups []string
}

// API_VERSION mirrors backend/v.mod. Keeping it in the binary makes runtime
// documentation independent of whether v.mod is copied into a container.
const api_version = '0.5.0'

// build_openapi_document builds the OpenAPI document from registered routes.
pub fn (app &AliasApp) build_openapi_document(tag_definitions []veb.OpenApiTagConfig) !veb.OpenApiDocument {
	mut doc := veb.new_openapi(
		title:                 'RuoQi-v API'
		description:           '本服务后端接口。路径由当前运行的路由表实时生成；业务失败时仍返回状态码 200，并通过非零业务码表示错误。'
		version:               api_version
		openapi_version:       '3.2.0'
		default_errors:        false
		security_errors:       false
		controller_security:   build_openapi_controller_security(app)
		tag_definitions:       tag_definitions
		response_descriptions: {
			'200': '业务响应。即使业务处理失败，状态码也为 200，并通过非零业务码表示错误。'
		}
		security_schemes:      openapi_security_schemes()
		security:              openapi_secured_security()
	)!
	doc.add_app[AliasApp, Context](app)!
	// Validate operation IDs and security references during startup/export, not
	// on the first request to /openapi.json.
	_ = doc.json(false)!
	return doc
}

fn build_openapi_controller_security(app &AliasApp) map[string][]map[string][]string {
	mut controller_security := app.openapi_controller_security.clone()
	// Root routes are public; secured controllers inherit the document default.
	controller_security[typeof(AliasApp{}).name] = []map[string][]string{}
	return controller_security
}

fn openapi_security_schemes() map[string]json2.Any {
	bearer := map[string]json2.Any{
		'type':         'http'
		'scheme':       'bearer'
		'bearerFormat': 'JWT'
		'description':  '从身份认证接口获取的访问令牌。'
	}
	access_key := map[string]json2.Any{
		'type':        'apiKey'
		'in':          'header'
		'name':        'X-Access-Key'
		'description': '访问密钥认证：访问密钥标识。需与时间戳和签名请求头共同使用。'
	}
	timestamp := map[string]json2.Any{
		'type':        'apiKey'
		'in':          'header'
		'name':        'X-Timestamp'
		'description': '访问密钥认证：请求时间戳，单位为秒。'
	}
	signature := map[string]json2.Any{
		'type':        'apiKey'
		'in':          'header'
		'name':        'X-Signature'
		'description': '访问密钥认证：请求签名。对请求方法、请求路径、请求体摘要和时间戳依次拼接后，使用密钥计算消息认证码并进行编码。'
	}
	return {
		'bearerAuth':    bearer
		'accessKeyAuth': access_key
		'timestampAuth': timestamp
		'signatureAuth': signature
	}
}

fn openapi_secured_security() []map[string][]string {
	return [
		{
			'bearerAuth': []string{}
		},
		{
			'accessKeyAuth': []string{}
			'timestampAuth': []string{}
			'signatureAuth': []string{}
		},
	]
}

fn openapi_surfaces() []OpenApiSurface {
	return [
		OpenApiSurface{
			name:   'platform'
			label:  '平台端'
			groups: ['platform']
		},
		openapi_business_surface(),
		OpenApiSurface{
			name:   'shared'
			label:  '共享能力'
			groups: ['shared']
		},
		OpenApiSurface{
			name:   'internal'
			label:  '内部能力'
			groups: ['internal']
		},
	]
}

// clone_json_any returns an independently owned JSON value from a borrow. json2.Any
// has no IClone implementation, so use its JSON representation as an explicit value copy.
fn clone_json_any(value &json2.Any) json2.Any {
	return json2.decode[json2.Any]((*value).json_str()) or { json2.Any(json2.Null{}) }
}

fn openapi_value(value &map[string]json2.Any, key string) json2.Any {
	for item_key, item in value {
		if item_key == key {
			return clone_json_any(item)
		}
	}
	return json2.Any(json2.Null{})
}

fn openapi_string_value(values &map[string]string, key string) string {
	for item_key, item in values {
		if item_key == key {
			return (*item).clone()
		}
	}
	return ''
}

fn openapi_tag_groups(tag_definitions []veb.OpenApiTagConfig, controller_groups map[string]string) map[string]string {
	mut tag_groups := map[string]string{}
	for definition in tag_definitions {
		for controller in definition.controllers {
			group := controller_groups[controller] or { continue }
			tag_groups[definition.name] = group
		}
	}
	return tag_groups
}

fn openapi_surface_document_json(root map[string]json2.Any, surface OpenApiSurface, tag_groups map[string]string) string {
	mut paths := map[string]json2.Any{}
	mut used_tags := map[string]bool{}

	for path, path_item in openapi_value(&root, 'paths').as_map() {
		path_item_owner := clone_json_any(path_item)
		path_item_view := clone_json_any(&path_item_owner)
		mut belongs_to_surface := false
		mut path_tags := []string{}
		for _, operation in path_item_view.as_map() {
			operation_map := operation.as_map()
			for tag in openapi_value(&operation_map, 'tags').as_array() {
				path_tags << tag.str()
				group := openapi_string_value(&tag_groups, tag.str())
				if group in surface.groups {
					belongs_to_surface = true
				}
			}
		}
		if !belongs_to_surface {
			continue
		}

		paths[path] = path_item_owner
		for tag_name in path_tags {
			used_tags[tag_name] = true
		}
	}

	all_tags := openapi_value(&root, 'tags').as_array()
	mut tag_parents := map[string]string{}
	for i in 0 .. all_tags.len {
		tag_map := clone_json_any(&all_tags[i]).as_map()
		if 'name' !in tag_map || 'parent' !in tag_map {
			continue
		}
		tag_parents[openapi_value(&tag_map, 'name').str()] = openapi_value(&tag_map,
			'parent').str()
	}

	// Keep the complete tag ancestry so viewers can still build navigation.
	mut required_tags := map[string]bool{}
	for tag_name, _ in used_tags {
		required_tags[tag_name] = true
		mut parent := openapi_string_value(&tag_parents, tag_name)
		for parent != '' && parent !in required_tags {
			required_tags[parent] = true
			parent = openapi_string_value(&tag_parents, parent)
		}
	}
	mut surface_tags := []json2.Any{}
	for i in 0 .. all_tags.len {
		tag_map := clone_json_any(&all_tags[i]).as_map()
		if openapi_value(&tag_map, 'name').str() in required_tags {
			surface_tags << all_tags[i]
		}
	}

	mut document := map[string]json2.Any{}
	for key, value in root {
		document[key] = value
	}
	mut info := map[string]json2.Any{}
	for key, value in openapi_value(&document, 'info').as_map() {
		info[key] = value
	}
	info['title'] = 'RuoQi-v API · ${surface.label}'
	info['description'] = '${openapi_value(&info, 'description').str()}\n\n本视图仅包含 ${surface.name} 路由平面；完整文档见 /static/openapi.json。'
	document['info'] = json2.Any(info)
	document['paths'] = json2.Any(paths)
	document['tags'] = json2.Any(surface_tags)
	document['x-route-surface'] = surface.name
	return document.str()
}

fn build_openapi_surface_json(full_json string, surfaces []OpenApiSurface, tag_groups map[string]string) !map[string]string {
	decoded_root := json2.decode[json2.Any](full_json)!
	if decoded_root !is map[string]json2.Any {
		return error('OpenAPI root must be a JSON object')
	}
	mut documents := map[string]string{}
	for surface in surfaces {
		surface_root := json2.decode[json2.Any](full_json)!
		if surface_root !is map[string]json2.Any {
			return error('OpenAPI root must be a JSON object')
		}
		documents[surface.name] = openapi_surface_document_json(surface_root, surface, tag_groups)
	}
	return documents
}

// http://localhost:9009/static/openapi.json 获取由 veb 路由元数据实时生成的 OpenAPI 文档
@[description: '返回当前进程实时生成的 OpenAPI 3.2 文档。']
@['/static/openapi.json'; get]
fn (app &AliasApp) openapi_json(mut ctx Context) veb.Result {
	if !app.openapi_ready {
		ctx.res.set_status(.service_unavailable)
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'OpenAPI document is not initialized'
		))
	}
	// The document is rebuilt from the routes registered by this process.
	// Never let a browser or API viewer keep a document from a previous build.
	ctx.set_header(.cache_control, 'no-store')
	return app.openapi_document.serve(mut ctx.Context, true) or {
		ctx.res.set_status(.internal_server_error)
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Failed to render OpenAPI document: ${err}'
		))
	}
}

fn (app &AliasApp) openapi_surface_json_response(mut ctx Context, surface string) veb.Result {
	if !app.openapi_ready {
		ctx.res.set_status(.service_unavailable)
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'OpenAPI document is not initialized'
		))
	}
	document := app.openapi_surface_json[surface] or {
		ctx.res.set_status(.internal_server_error)
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'OpenAPI surface is not available: ${surface}'
		))
	}
	ctx.set_header(.cache_control, 'no-store')
	return ctx.send_response_to_client('application/json', document)
}

@[description: '返回平台端路由平面的 OpenAPI 3.2 文档。']
@['/static/openapi/platform.json'; get]
fn (app &AliasApp) openapi_platform_json(mut ctx Context) veb.Result {
	return app.openapi_surface_json_response(mut ctx, 'platform')
}

@[description: '返回共享能力路由平面的 OpenAPI 3.2 文档。']
@['/static/openapi/shared.json'; get]
fn (app &AliasApp) openapi_shared_json(mut ctx Context) veb.Result {
	return app.openapi_surface_json_response(mut ctx, 'shared')
}

@[description: '返回内部能力路由平面的 OpenAPI 3.2 文档。']
@['/static/openapi/internal.json'; get]
fn (app &AliasApp) openapi_internal_json(mut ctx Context) veb.Result {
	return app.openapi_surface_json_response(mut ctx, 'internal')
}

// setup_openapi_document builds and pins the document after conditional routes
// have been registered by the application composition root.
pub fn (mut app AliasApp) setup_openapi_document(tag_definitions []veb.OpenApiTagConfig) ! {
	app.openapi_document = app.build_openapi_document(tag_definitions)!
	app.openapi_surface_json = build_openapi_surface_json(app.openapi_document.json(false)!,
		openapi_surfaces(), openapi_tag_groups(tag_definitions, app.openapi_controller_groups))!
	app.openapi_ready = true
}
