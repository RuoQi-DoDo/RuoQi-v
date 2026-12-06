module test

import common.auth.verification
import encoding.base64

fn test_generate_captcha_verification() ! {
	mut service := verification.new_service()!
	token, captcha_image, captcha_text := service.generate_captcha()!
	assert captcha_text.len == 4
	assert captcha_image.starts_with('data:image/svg+xml;base64,')
	assert captcha_image.len > 100
	parts := token.split('.')
	assert parts.len == 2
	assert base64.url_decode_str(parts[0]).contains('"p":"captcha"')
}

fn test_verify_captcha_is_one_time() ! {
	mut service := verification.new_service()!
	token, _, captcha_text := service.generate_captcha()!
	assert service.verify_captcha(token, captcha_text)
	assert service.verify_captcha(token, captcha_text) == false
}

fn test_verify_captcha_wrong_text_does_not_consume() ! {
	mut service := verification.new_service()!
	token, _, captcha_text := service.generate_captcha()!
	assert service.verify_captcha(token, 'XXXX') == false
	assert service.verify_captcha(token, captcha_text)
}

fn test_generate_captcha() ! {
	c := verification.render_captcha()!
	assert c.text.len == 4
	assert c.image.starts_with('data:image/svg+xml;base64,')
	assert c.image.len > 100
}
