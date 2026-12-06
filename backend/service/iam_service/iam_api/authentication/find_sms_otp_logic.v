module authentication

import veb
import log
import common.auth.verification
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '发送短信验证码。']
@['/sms_otp'; post]
pub fn (app &Authentication) find_sms_otp_handler(mut ctx Context) veb.Result {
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
		msg:  'sms OTP generated'
	))
}

// ═══ DTO ═══
// GetOtpResp defined in find_email_otp_logic.v (shared via module scope)
