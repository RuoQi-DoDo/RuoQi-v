module runtime

import json2
import veb
import model { Context }

// API_VERSION mirrors backend/v.mod. Keeping it in the binary makes runtime
// documentation independent of whether v.mod is copied into a container.
const api_version = '0.5.0'

// build_openapi_document builds the OpenAPI document from registered routes.
pub fn (app &AliasApp) build_openapi_document(tag_definitions []veb.OpenApiTagConfig) !veb.OpenApiDocument {
	mut controller_security := app.openapi_controller_security.clone()
	// Root routes are public; secured controllers inherit the document default.
	controller_security[typeof(AliasApp{}).name] = []map[string][]string{}
	mut doc := veb.new_openapi(
		title:                 'RuoQi-v API'
		description:           '本服务后端接口。路径由当前运行的路由表实时生成；业务失败时仍返回状态码 200，并通过非零业务码表示错误。'
		version:               api_version
		openapi_version:       '3.2.0'
		default_errors:        false
		security_errors:       false
		controller_security:   controller_security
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

fn openapi_surface_names() []string {
	return ['platform', 'business', 'shared', 'internal']
}

fn openapi_surface_label(surface string) string {
	return match surface {
		'platform' { '平台端' }
		'business' { '商户端' }
		'shared' { '共享能力' }
		'internal' { '内部能力' }
		else { surface }
	}
}

// openapi_surface_prefixes maps API ownership to the route directory that
// registered it. /job is platform-owned even though its public path does not
// carry the /platform prefix.
fn openapi_surface_prefixes(surface string) []string {
	return match surface {
		'platform' { ['/platform', '/job'] }
		'business' { ['/business'] }
		'shared' { ['/base', '/iam', '/fms', '/msg', '/pay'] }
		'internal' { ['/database', '/mcp'] }
		else { [] }
	}
}

fn openapi_path_matches_prefix(path string, prefix string) bool {
	return path == prefix || path.starts_with('${prefix}/')
}

fn openapi_value(value map[string]json2.Any, key string) json2.Any {
	return value[key] or { json2.Any(json2.Null{}) }
}

fn openapi_surface_document_json(root map[string]json2.Any, surface string) string {
	prefixes := openapi_surface_prefixes(surface)
	mut paths := map[string]json2.Any{}
	mut used_tags := map[string]bool{}

	for path, path_item in openapi_value(root, 'paths').as_map() {
		mut belongs_to_surface := false
		for prefix in prefixes {
			if openapi_path_matches_prefix(path, prefix) {
				belongs_to_surface = true
				break
			}
		}
		if !belongs_to_surface {
			continue
		}

		paths[path] = path_item
		for _, operation in path_item.as_map() {
			operation_map := operation.as_map()
			if 'tags' in operation_map {
				for tag in openapi_value(operation_map, 'tags').as_array() {
					used_tags[tag.str()] = true
				}
			}
		}
	}

	all_tags := openapi_value(root, 'tags').as_array()
	mut tag_parents := map[string]string{}
	for tag in all_tags {
		tag_map := tag.as_map()
		if 'name' !in tag_map || 'parent' !in tag_map {
			continue
		}
		tag_parents[openapi_value(tag_map, 'name').str()] = openapi_value(tag_map,
			'parent').str()
	}

	// Keep the complete tag ancestry so viewers can still build navigation.
	mut required_tags := map[string]bool{}
	for tag_name, _ in used_tags {
		required_tags[tag_name] = true
		mut parent := tag_parents[tag_name] or { '' }
		for parent != '' && parent !in required_tags {
			required_tags[parent] = true
			parent = tag_parents[parent] or { '' }
		}
	}
	mut surface_tags := []json2.Any{}
	for tag in all_tags {
		if openapi_value(tag.as_map(), 'name').str() in required_tags {
			surface_tags << tag
		}
	}

	mut document := map[string]json2.Any{}
	for key, value in root {
		document[key] = value
	}
	mut info := map[string]json2.Any{}
	for key, value in openapi_value(document, 'info').as_map() {
		info[key] = value
	}
	info['title'] = 'RuoQi-v API · ${openapi_surface_label(surface)}'
	info['description'] = '${openapi_value(info, 'description').str()}\n\n本视图仅包含 ${surface} 路由平面；完整文档见 /static/openapi.json。'
	document['info'] = json2.Any(info)
	document['paths'] = json2.Any(paths)
	document['tags'] = json2.Any(surface_tags)
	document['x-route-surface'] = surface
	return document.str()
}

fn build_openapi_surface_json(full_json string) !map[string]string {
	root := json2.decode[json2.Any](full_json)!
	if root !is map[string]json2.Any {
		return error('OpenAPI root must be a JSON object')
	}
	mut documents := map[string]string{}
	for surface in openapi_surface_names() {
		documents[surface] = openapi_surface_document_json(root.as_map(), surface)
	}
	return documents
}

// setup_openapi_document builds and pins the document after conditional routes
// have been registered by the application composition root.
pub fn (mut app AliasApp) setup_openapi_document(tag_definitions []veb.OpenApiTagConfig) ! {
	app.openapi_document = app.build_openapi_document(tag_definitions)!
	app.openapi_surface_json = build_openapi_surface_json(app.openapi_document.json(false)!)!
	app.openapi_ready = true
}
