module authentication

import veb
import log
import common.auth.verification
import common.api
import model { Context }

// ═══ Handler ═══
@[description: '获取图形验证码。']
@['/captcha'; get; post]
pub fn (app &Authentication) find_image_captcha_handler(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	mut verification_service := ctx.verification_service() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Verification store is not configured'
		))
	}
	captcha_token, captcha_image, _ := verification_service.generate_captcha() or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'Internal Server Error: ${err}'
		))
	}
	return ctx.json(api.json_success(
		data: GetCaptchaResp{
			captcha_token: captcha_token
			captcha_image: captcha_image
		}
		msg:  'captcha generated'
	))
}

// ═══ DTO ═══
pub struct GetCaptchaResp {
	captcha_token string @[json: 'captchaToken'; description: '验证码令牌']
	captcha_image string @[json: 'captchaImage'; description: '验证码图片']
}
