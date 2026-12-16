module smslog

import dto
import veb
import log
import time
import rand
import json2 as json
import model.schema_msg { MsgSmsLog }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '创建短信日志。']
@[veb.OpenApiSummary('创建短信日志')]
@['/create'; post; veb.OpenApi('create_sms_log_metadata')]
pub fn (app &SmsLog) create_sms_log_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[CreateSmsLogReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := create_sms_log_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &SmsLog) create_sms_log_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateSmsLogReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_sms_log_usecase(mut ctx Context, req CreateSmsLogReq) !dto.MsgResp {
	create_sms_log_domain(&req)!
	return create_sms_log_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_sms_log_domain(req &CreateSmsLogReq) ! {
	if req.phone_number == '' {
		return error('phone number is required')
	}
	if req.provider == '' {
		return error('provider is required')
	}
}

// ═══ DTO ═══
pub struct CreateSmsLogReq {
	phone_number string @[json: 'phoneNumber'; description: '电话号码']
	content      string @[json: 'content'; description: '内容']
	send_status  u8     @[json: 'sendStatus'; description: '发送状态：0 未知，1 成功，2 失败']
	provider     string @[json: 'provider'; description: '服务提供商']
}

// ═══ Repository ═══
fn create_sms_log_repo(mut ctx Context, req CreateSmsLogReq) !dto.MsgResp {
	time_now := time.now()
	sms_log := MsgSmsLog{
		id:           rand.uuid_v7()
		phone_number: req.phone_number
		content:      req.content
		send_status:  req.send_status
		provider:     req.provider
		creator_id:   ctx.svc_iam.user_id
		updater_id:   ctx.svc_iam.user_id
		created_at:   time_now
		updated_at:   time_now
	}

	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	sql db {
		insert sms_log into MsgSmsLog
	} or { return error('Failed to create SmsLog: ${err}') }

	return dto.MsgResp{
		msg: 'SmsLog created successfully'
	}
}
