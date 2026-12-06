// ==============================================================================
// jwt_test.v — JWT 签发 / 验证 / 解析测试
// 对应 jwt.v：sign_payload / verify_and_decode / decode_payload
// 数据结构定义见 jwt_struct.v。
// ==============================================================================
module test

import common.auth.access_token
import time
import encoding.base64
import os

const ed25519_rfc8032_empty_signature = '5VZDAMNgrHKQhuLMgG6CioSHfx645dl02HPgZSJJAVVfuIIVkKM7rMYeOXAc-bRr0lv18FlbviRlUUFDjnoQCw'

struct TestPayload {
	access_token.BasePayload
pub:
	value string
}

// ---- sign_payload + verify_and_decode ---------------------------------------

fn test_sign_and_verify_roundtrip() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'roundtrip-user'
			exp: now + 300
			nbf: now
			iat: now
			jti: 'jti-rt'
		}
		value:       '67890'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	decoded := access_token.verify_and_decode[TestPayload](algorithm, token)!

	assert decoded.iss == payload.iss
	assert decoded.sub == payload.sub
	assert decoded.jti == payload.jti
	assert decoded.value == payload.value
}

fn test_verify_and_decode_wrong_key() ! {
	algorithm := test_jwt_algorithm()!
	wrong_algorithm := test_wrong_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'wrong-key-test'
			exp: now + 300
			nbf: now
			iat: now
			jti: 'wrong-key-jti'
		}
		value:       '12345'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	_ := access_token.verify_and_decode[TestPayload](wrong_algorithm, token) or {
		assert true
		return
	}
	assert false, 'verify_and_decode should fail with the wrong public key'
}

fn test_verify_and_decode_expired() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'exp-test'
			exp: now - 1
			nbf: now - 120
			iat: now - 120
			jti: 'expired-jti'
		}
		value:       '12345'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	_ := access_token.verify_and_decode[TestPayload](algorithm, token) or {
		assert true
		return
	}
	assert false, 'verify_and_decode should fail for expired token'
}

fn test_verify_and_decode_not_yet_valid() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'future-test'
			exp: now + 7200
			nbf: now + 3600 // 1 小时后才生效
			iat: now
			jti: 'future-jti'
		}
		value:       '99999'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	_ := access_token.verify_and_decode[TestPayload](algorithm, token) or {
		assert true
		return
	}
	assert false, 'verify_and_decode should fail for not-yet-valid token'
}

fn test_verify_and_decode_tampered_payload() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'tamper-test'
			exp: now + 300
			nbf: now
			iat: now
			jti: 'tamper-jti'
		}
		value:       '11111'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	parts := token.split('.')
	// 篡改 payload 部分
	tampered := '${parts[0]}.TAMPERED.${parts[2]}'
	_ := access_token.verify_and_decode[TestPayload](algorithm, tampered) or {
		assert true
		return
	}
	assert false, 'verify_and_decode should reject tampered token'
}

// ---- decode_payload ---------------------------------------------------------

fn test_decode_payload() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'decode-test'
			exp: now + 3600
			nbf: now
			iat: now
			jti: 'decode-jti'
		}
		value:       '54321'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	decoded := access_token.decode_payload[TestPayload](token)!
	assert decoded.sub == 'decode-test'
	assert decoded.value == '54321'
}

fn test_decode_payload_invalid_format() {
	_ := access_token.decode_payload[TestPayload]('not.a.token') or {
		assert true
		return
	}
	assert false, 'decode_payload should fail for invalid format'
}

fn test_eddsa_matches_rfc8032_signature() ! {
	algorithm := test_jwt_algorithm()!
	signature := algorithm.sign([]u8{})!
	assert base64.url_encode(signature) == ed25519_rfc8032_empty_signature
}

fn test_jwt_header_uses_algorithm_identifier() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := TestPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'header-test'
			exp: now + 300
			nbf: now
			iat: now
			jti: 'header-jti'
		}
		value:       '12345'
	}
	token := access_token.sign_payload[TestPayload](algorithm, payload)!
	header := base64.url_decode(token.split('.')[0]).bytestr()
	assert header.contains('"alg":"EdDSA"')
}

fn test_rejects_mismatched_key_pair() {
	_ := access_token.new_eddsa_algorithm_from_files(os.join_path(@DIR, 'testdata',
		'eddsa_private.key'), os.join_path(@DIR, 'testdata', 'eddsa_wrong_public.key')) or {
		assert err.msg().contains('do not match')
		return
	}
	assert false, 'mismatched Ed25519 keys must be rejected'
}

fn test_algorithm_factory_selects_configured_implementation() ! {
	algorithm := access_token.new_jwt_algorithm_from_files('eddsa', os.join_path(@DIR, 'testdata',
		'eddsa_private.key'), os.join_path(@DIR, 'testdata', 'eddsa_public.key'))!
	assert algorithm.alg() == 'EdDSA'
}

fn test_algorithm_factory_rejects_unknown_implementation() {
	_ := access_token.new_jwt_algorithm_from_files('unknown', 'private', 'public') or {
		assert err.msg().contains('unsupported signing algorithm')
		return
	}
	assert false, 'unknown JWT algorithms must be rejected'
}
