module test

import common.auth.verification
import encoding.base64

fn test_generate_otp() ! {
	mut service := verification.new_service()!
	token, code := service.generate_otp()!
	assert code.len == 5
	for ch in code {
		assert ch >= `0` && ch <= `9`
	}
	parts := token.split('.')
	assert parts.len == 2
	payload := base64.url_decode_str(parts[0])
	assert payload.contains('"v":1')
	assert payload.contains('"p":"otp"')
}

fn test_verify_otp_is_one_time() ! {
	mut service := verification.new_service()!
	token, code := service.generate_otp()!
	assert service.verify_otp(token, code)
	assert service.verify_otp(token, code) == false
}

fn test_wrong_code_does_not_consume_valid_token() ! {
	mut service := verification.new_service()!
	token, code := service.generate_otp()!
	wrong_code := if code == '00000' { '00001' } else { '00000' }
	assert service.verify_otp(token, wrong_code) == false
	assert service.verify_otp(token, code)
	assert service.verify_otp(token, code) == false
}

fn test_otp_tokens_have_purpose_isolation() ! {
	mut service := verification.new_service()!
	token, code := service.generate_otp()!
	assert service.verify_captcha(token, code) == false
	assert service.verify_otp(token, code)
}

fn test_tampered_payload_is_rejected() ! {
	mut service := verification.new_service()!
	token, code := service.generate_otp()!
	parts := token.split('.')
	forged_payload := base64.url_encode_str('{"v":1,"p":"otp","exp":9999999999,"nonce":"forged"}')
	assert service.verify_otp('${forged_payload}.${parts[1]}', code) == false
}
