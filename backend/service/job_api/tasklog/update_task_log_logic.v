module tasklog

import dto
import veb
import log
import time
import json2 as json
import model.schema_job { JobTaskLog }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '更新任务日志。']
@[veb.OpenApiSummary('更新任务日志')]
@['/update'; post; veb.OpenApi('update_task_log_metadata')]
pub fn (app &TaskLog) update_task_log_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[UpdateTaskLogReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := update_task_log_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &TaskLog) update_task_log_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[UpdateTaskLogReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn update_task_log_usecase(mut ctx Context, req UpdateTaskLogReq) !dto.MsgResp {
	update_task_log_domain(&req)!
	return update_task_log_repo(mut ctx, req)
}

// ═══ Domain ═══
fn update_task_log_domain(req &UpdateTaskLogReq) ! {
	if req.id == '' {
		return error('task log id is required')
	}
}

// ═══ DTO ═══
pub struct UpdateTaskLogReq {
	id             string     @[json: 'id'; description: '唯一标识']
	finished_at    ?time.Time @[json: 'finishedAt'; description: '完成时间']
	result         ?u8        @[json: 'result'; description: '执行结果']
	task_task_logs ?string    @[json: 'taskTaskLogs'; description: '父任务 ID']
}

// ═══ Repository ═══
fn update_task_log_repo(mut ctx Context, req UpdateTaskLogReq) !dto.MsgResp {
	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer { ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') } }

	time_now := time.now()
	// vfmt off
	up_expr := {
		if v := req.finished_at {
			finished_at == v
		},
		if v := req.result {
			result == v
		},
		if v := req.task_task_logs {
			task_task_logs == v
		},
		updater_id == ctx.svc_iam.user_id,
		updated_at == time_now
	}
	// vfmt on

	sql db {
		dynamic update JobTaskLog set up_expr where id == req.id
	} or { return error('Failed to execute SQL query: ${err}') }

	return dto.MsgResp{
		msg: 'TaskLog updated successfully'
	}
}
