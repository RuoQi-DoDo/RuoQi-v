module demo_order

import veb
import log
import time
import model.schema_pay { PayDemoOrder }
import common.api
import model { Context }
import json2 as json

// ═══ Handler ═══
@[description: '查询示例订单列表。']
@[veb.OpenApiSummary('查询示例订单列表')]
@['/all'; get; veb.OpenApi('find_pay_demo_order_all_metadata')]
pub fn (app &DemoOrder) find_pay_demo_order_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[PayDemoOrderListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_pay_demo_order_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &DemoOrder) find_pay_demo_order_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[PayDemoOrderListReq](query: false)!
	operation.response[PayDemoOrderListResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_pay_demo_order_all_usecase(mut ctx Context, req PayDemoOrderListReq) !PayDemoOrderListResp {
	find_pay_demo_order_all_domain(&req)!
	return find_pay_demo_order_all_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_pay_demo_order_all_domain(req &PayDemoOrderListReq) ! {
	if req.page <= 0 {
		return error('page must be greater than 0')
	}
	if req.page_size <= 0 {
		return error('page_size must be greater than 0')
	}
}

// ═══ DTO ═══
pub struct PayDemoOrderListReq {
	page       int    @[json: 'page'; description: '页码，从 1 开始']
	page_size  int    @[json: 'pageSize'; description: '每页记录数']
	user_id    string @[json: 'userId'; description: '用户 ID']
	spu_name   string @[json: 'spuName'; description: '商品 SPU 名称']
	pay_status []u8   @[json: 'payStatus'; description: '支付状态']
}

pub struct PayDemoOrderData {
	id               string  @[json: 'id'; description: '唯一标识']
	user_id          string  @[json: 'userId'; description: '用户 ID']
	spu_id           u64     @[json: 'spuId'; description: '商品 SPU ID']
	spu_name         string  @[json: 'spuName'; description: '商品 SPU 名称']
	price            int     @[json: 'price'; description: '支付金额（分）']
	pay_status       u8      @[json: 'payStatus'; description: '支付状态']
	pay_order_id     ?string @[json: 'payOrderId'; description: '支付订单 ID']
	pay_channel_code ?string @[json: 'payChannelCode'; description: '支付渠道编码']
	pay_refund_id    ?string @[json: 'payRefundId'; description: '退款单 ID']
	refund_price     ?int    @[json: 'refundPrice'; description: '退款金额（分）']
	updater_id       ?string @[json: 'updaterId'; description: '更新者 ID']
	creator_id       ?string @[json: 'creatorId'; description: '创建者 ID']
	created_at       string  @[json: 'createdAt'; description: '创建时间']
	updated_at       string  @[json: 'updatedAt'; description: '更新时间']
	deleted_at       string  @[json: 'deletedAt'; description: '删除时间']
}

pub struct PayDemoOrderListResp {
	total int                @[description: '总记录数']
	data  []PayDemoOrderData @[description: '响应数据']
}

// ═══ Repository ═══
fn find_pay_demo_order_all_repo(mut ctx Context, req PayDemoOrderListReq) !PayDemoOrderListResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	mut count := sql db {
		select count from PayDemoOrder where del_flag == 0
	} or { return error('Failed to execute SQL query: ${err}') }

	offset_num := (req.page - 1) * req.page_size
	// vfmt off
	where_expr := {
		del_flag == 0,
		if req.user_id != '' {user_id == req.user_id},
		if req.spu_name != '' {spu_name == req.spu_name},
		if req.pay_status.len > 0 {pay_status in req.pay_status}
	}
	// vfmt on
	result := sql db {
		dynamic select from PayDemoOrder where where_expr limit req.page_size offset offset_num
	} or { return error('Failed to execute SQL query: ${err}') }

	mut datalist := []PayDemoOrderData{}
	for row in result {
		datalist << PayDemoOrderData{
			id:               row.id
			user_id:          row.user_id
			spu_id:           row.spu_id
			spu_name:         row.spu_name
			price:            row.price
			pay_status:       row.pay_status
			pay_order_id:     row.pay_order_id
			pay_channel_code: row.pay_channel_code
			pay_refund_id:    row.pay_refund_id
			refund_price:     row.refund_price
			creator_id:       row.creator_id
			updater_id:       row.updater_id
			created_at:       row.created_at.format_ss()
			updated_at:       row.updated_at.format_ss()
			deleted_at:       (row.deleted_at or { time.Time{} }).format_ss()
		}
	}

	return PayDemoOrderListResp{
		total: count
		data:  datalist
	}
}
