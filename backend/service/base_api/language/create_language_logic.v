module language

import dto
import veb
import log
import time
import rand
import json2 as json
import model.schema_base { BaseLanguage }
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '创建系统支持的语言。']
@[veb.OpenApiSummary('创建系统支持的语言')]
@['/create'; post; veb.OpenApi('create_language_metadata')]
pub fn (app &Language) create_language_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	req := json.decode[CreateLanguageReq](ctx.req.data) or {
		return ctx.json(api.json_error(code: api.err_common_param_invalid, msg: err.msg()))
	}

	result := create_language_usecase(mut ctx, req) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}

	return ctx.json(api.json_success(data: result))
}

fn (app &Language) create_language_metadata(mut operation veb.OpenApiHandler) ! {
	operation.request[CreateLanguageReq](query: false)!
	operation.response[dto.MsgResp](envelope: 'data')!
}

// ═══ Use Case ═══
pub fn create_language_usecase(mut ctx Context, req CreateLanguageReq) !dto.MsgResp {
	create_language_domain(&req)!
	return create_language_repo(mut ctx, req)
}

// ═══ Domain ═══
fn create_language_domain(req &CreateLanguageReq) ! {
	if req.language_code == '' {
		return error('language_code is required')
	}
	if req.language_self_proclaimed == '' {
		return error('language_self_proclaimed is required')
	}
}

// if req.service_name == '' {
// 	return error('service_name is required')
// }
// }

// ═══ DTO ═══
pub struct CreateLanguageReq {
	language_self_proclaimed string @[json: 'languageSelfProclaimed'; description: '语言自称']
	language_code            string @[json: 'languageCode'; description: '语言代码']
	two_letter_code          string @[json: 'twoLetterCode'; description: '两位字母代码']
	three_letter_code        string @[json: 'threeLetterCode'; description: '三位字母代码']
	utf8_encoding            string @[json: 'utf8Encoding'; description: 'UTF-8 编码']
	sort                     ?int   @[json: 'sort'; description: '排序值，数字越小越靠前']
	status                   u8     @[json: 'status'; description: '状态：0 禁用，1 启用']
	is_basic                 u8     @[json: 'isBasic'; description: '是否为基础数据']
}

// ═══ Repository ═══
fn create_language_repo(mut ctx Context, req CreateLanguageReq) !dto.MsgResp {
	time_now := time.now()
	base_language := BaseLanguage{
		id:                       rand.uuid_v7()
		language_self_proclaimed: req.language_self_proclaimed
		language_code:            req.language_code
		two_letter_code:          req.two_letter_code
		three_letter_code:        req.three_letter_code
		utf8_encoding:            req.utf8_encoding
		sort:                     req.sort
		status:                   req.status
		is_basic:                 req.is_basic
		created_at:               time_now
		updated_at:               time_now
	}

	db, conn := ctx.acquire_scoped() or { return error('Failed to acquire DB conn: ${err}') }
	defer {
		ctx.dbpool.release(conn) or { log.warn('Failed to release conn: ${err}') }
	}

	sql db {
		insert base_language into BaseLanguage
	} or { return error('Failed to create Currency: ${err}') }

	return dto.MsgResp{
		msg: 'Language created successfully'
	}
}
