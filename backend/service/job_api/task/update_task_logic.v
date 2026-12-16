module task

import dto
import veb
import log
import time
import json2 as json
import model.schema_job { JobTask }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '更新定时任务。']
@[veb.OpenApiSummary('更新定时任务')]
@['/update'; post; veb.OpenApi('update_task_metadata')]
pub fn (app &Task) update_task_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[UpdateTaskReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := update_task_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Task) update_task_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateTaskReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_task_usecase(mut ctx Context, req UpdateTaskReq) !dto.MsgResp {
	update_task_domain(&req)!
	return update_task_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_task_domain(req &UpdateTaskReq) ! {
	if req.id == '' {
		return error('task id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateTaskReq {
	id              string  @[json: 'id'; description: '唯一标识']
	name            ?string @[json: 'name'; description: '名称']
	task_group      ?string @[json: 'taskGroup'; description: '任务分组']
	cron_expression ?string @[json: 'cronExpression'; description: 'Cron 表达式']
	pattern         ?string @[json: 'pattern'; description: '任务模式']
	payload         ?string @[json: 'payload'; description: '任务载荷']
	status          ?u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
}

// ═══ Repository ═══
fn update_task_repo(mut ctx Context, req UpdateTaskReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	// vfmt off
	up_expr := {
		if v := req.name {
			name == v
		},
		if v := req.task_group {
			task_group == v
		},
		if v := req.cron_expression {
			cron_expression == v
		},
		if v := req.pattern {
			pattern == v
		},
		if v := req.payload {
			payload == v
		},
		if v := req.status {
			status == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time.now()
	}
	// vfmt on

	sql db {
		dynamic update JobTask set up_expr where id == req.id
	} or { return error('Failed to execute SQL query: ${err}') }

	return dto.MsgResp{
		msg: 'Task updated successfully'
	}
}
