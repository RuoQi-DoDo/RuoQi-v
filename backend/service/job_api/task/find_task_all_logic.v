module task

import veb
import log
import time
import model.schema_job { JobTask }
import common.api
import model { Context }
import json2 as json

// ═══ Handler ═══
@[description: '查询定时任务列表。']
@[veb.OpenApiSummary('查询定时任务列表')]
@['/all'; get; veb.OpenApi('find_task_all_metadata')]
pub fn (app &Task) find_task_all_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[TaskListReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := find_task_all_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Task) find_task_all_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[TaskListReq](query: false)!
	operation.response[TaskListResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn find_task_all_usecase(mut ctx Context, req TaskListReq) !TaskListResp {
	find_task_all_domain(&req)!
	return find_task_all_repo(mut ctx, req)
}

// ═══ Domain ═══
fn find_task_all_domain(req &TaskListReq) ! {
	if req.page <= 0 {
		return error('page must be greater than 0')
	}
	if req.page_size <= 0 {
		return error('page_size must be greater than 0')
	}
}

// ═══ DTO ═══
pub struct TaskListReq {
	page       int    @[json: 'page'; description: '页码，从 1 开始']
	page_size  int    @[json: 'pageSize'; description: '每页记录数']
	name       string @[json: 'name'; description: '名称']
	task_group string @[json: 'taskGroup'; description: '任务分组']
	status     []u8   @[json: 'status'; description: '状态：0 禁用，1 启用']
}

pub struct TaskData {
	id              string  @[json: 'id'; description: '唯一标识']
	name            string  @[json: 'name'; description: '任务名称']
	task_group      string  @[json: 'taskGroup'; description: '任务分组']
	cron_expression string  @[json: 'cronExpression'; description: 'Cron 表达式']
	pattern         string  @[json: 'pattern'; description: '任务执行模式']
	payload         string  @[json: 'payload'; description: '任务载荷']
	status          u8      @[json: 'status'; description: '状态：0 禁用，1 启用']
	updater_id      ?string @[json: 'updaterId'; description: '更新者 ID']
	creator_id      ?string @[json: 'creatorId'; description: '创建者 ID']
	created_at      string  @[json: 'createdAt'; description: '创建时间']
	updated_at      string  @[json: 'updatedAt'; description: '更新时间']
	deleted_at      string  @[json: 'deletedAt'; description: '删除时间']
}

pub struct TaskListResp {
	total int        @[description: '总记录数']
	data  []TaskData @[description: '响应数据']
}

// ═══ Repository ═══
fn find_task_all_repo(mut ctx Context, req TaskListReq) !TaskListResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	mut count := sql db {
		select count from JobTask where del_flag == 0
	} or { return error('Failed to execute SQL query: ${err}') }

	offset_num := (req.page - 1) * req.page_size
	// vfmt off
	where_expr := {
		del_flag == 0,
		if req.name != '' {name == req.name},
		if req.task_group != '' {task_group == req.task_group},
		if req.status.len > 0 {status in req.status}
	}
	// vfmt on
	result := sql db {
		dynamic select from JobTask where where_expr limit req.page_size offset offset_num
	} or { return error('Failed to execute SQL query: ${err}') }

	mut datalist := []TaskData{}
	for row in result {
		datalist << TaskData{
			id:              row.id
			name:            row.name
			task_group:      row.task_group
			cron_expression: row.cron_expression
			pattern:         row.pattern
			payload:         row.payload
			status:          row.status
			creator_id:      row.creator_id
			updater_id:      row.updater_id
			created_at:      row.created_at.format_ss()
			updated_at:      row.updated_at.format_ss()
			deleted_at:      (row.deleted_at or { time.Time{} }).format_ss()
		}
	}

	return TaskListResp{
		total: count
		data:  datalist
	}
}
