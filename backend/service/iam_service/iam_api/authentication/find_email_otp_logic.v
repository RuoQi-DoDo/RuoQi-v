module authentication

import veb
import log
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '发送邮箱验证码。']
@[veb.OpenApiSummary('发送邮箱验证码')]
@['/email_otp'; post; veb.OpenApi('find_email_otp_metadata')]
pub fn (app &Authentication) find_email_otp_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	mut verification_service := ctx.verification_service() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Verification store is not configured'
		))
	}
	_, otp_token := verification_service.generate_otp() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(
		data: GetOtpResp{
			otp_token: otp_token
		}
		msg:  'email OTP generated'
	))
}

fn (app &Authentication) find_email_otp_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[GetOtpResp](envelope: 'data')!
}

// ═══ DTO ═══
pub struct GetOtpResp {
	otp_token string @[json: 'otpToken'; description: '一次性验证码令牌']
}
