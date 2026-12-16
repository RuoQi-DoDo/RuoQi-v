module internal

import log
import mcp
import net.http
import veb
import model { App, Context }
import route.runtime { AliasApp, register_routes_no_auth }

// BaseMcp — 基础资料 MCP 服务的 HTTP 控制器（Streamable HTTP，挂载在 /mcp）。
pub struct BaseMcp {
	App
pub mut:
	mcp_server &mcp.Server = unsafe { nil }
}

@[veb.OpenApiTagProvider]
fn (app &BaseMcp) openapi_tags() []veb.OpenApiTagConfig {
	return [
		veb.OpenApiTagConfig{
			name:        'system.mcp'
			summary:     'MCP'
			description: '基础资料 MCP Streamable HTTP 入口。'
			parent:      'system'
		},
	]
}

// index — /mcp 上的 GET / POST / DELETE（MCP Streamable HTTP）。
@[description: 'MCP Streamable HTTP 入口。']
@[veb.OpenApiSummary('MCP Streamable HTTP 入口')]
@['/'; post; get; delete]
fn (c &BaseMcp) index(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	if isnil(c.mcp_server) {
		ctx.res.set_status(.service_unavailable)
		return ctx.send_response_to_client('application/json',
			'{"error":"base mcp server is not available"}')
	}

	resp_value := c.mcp_server.handle_http_request(ctx.req)
	// http.Response methods use value receivers, so keep one heap owner and
	// borrow all response fields and methods through it.
	resp := &http.Response{
		body:         resp_value.body
		header:       resp_value.header
		trailers:     resp_value.trailers
		status_code:  resp_value.status_code
		status_msg:   resp_value.status_msg
		http_version: resp_value.http_version
	}

	ctx.res.set_status(resp.status())
	for key in resp.header.keys() {
		for value in resp.header.custom_values(key.clone(), exact: true) {
			ctx.set_custom_header(key, value) or {}
		}
	}
	mime := resp.header.get(.content_type) or { 'application/json' }
	return ctx.send_response_to_client(mime, resp.body)
}

// routes_internal_mcp — 挂载基础资料 MCP 服务：/mcp。
//
// MCP 工具操作的是基础资料表（货币 / 语言 / 国家地区 / 行政区划 / UTC），
// 因此与 routes_shared_base 同源部署：需要基础资料的服务一并开放 MCP。
pub fn routes_internal_mcp(mut app AliasApp, mut ctx Context) {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	mut ctrl := &BaseMcp{
		mcp_server: app.mcp_server
	}
	register_routes_no_auth[BaseMcp](mut app, mut ctrl, '/mcp', mut ctx)
}
