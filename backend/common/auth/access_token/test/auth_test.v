// ==============================================================================
// auth_test.v — 认证会话测试
// 对应 auth.v：AuthPayload / generate / verify
// ==============================================================================
module test

import common.auth.access_token
import time

// ---- generate ---------------------------------------------------------------

fn test_generate() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := access_token.AuthPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'user-123'
			exp: now + 3600
			nbf: now
			iat: now
			jti: 'jti-001'
		}
		client_ip:   '10.0.0.1'
		device_id:   'dev-a'
		realm:       'platform'
	}
	token := access_token.generate(algorithm, payload)!
	dump(token)
	assert typeof(token).name == 'string'
	assert token != ''
	assert token.split('.').len == 3
	decoded := access_token.verify_and_decode[access_token.AuthPayload](algorithm, token)!
	assert decoded.realm == 'platform'
}

// ---- verify -----------------------------------------------------------------

fn test_verify() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := access_token.AuthPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'user-123'
			exp: now + 3600
			nbf: now
			iat: now
			jti: 'jti-ver'
		}
	}
	token := access_token.generate(algorithm, payload)!
	assert access_token.verify(algorithm, token) == true
}

fn test_verify_wrong_key() ! {
	algorithm := test_jwt_algorithm()!
	wrong_algorithm := test_wrong_jwt_algorithm()!
	now := time.now().unix()
	payload := access_token.AuthPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'u1'
			exp: now + 3600
			nbf: now
			iat: now
			jti: 'j1'
		}
	}
	token := access_token.generate(algorithm, payload)!
	assert access_token.verify(wrong_algorithm, token) == false
}

fn test_verify_expired() ! {
	algorithm := test_jwt_algorithm()!
	now := time.now().unix()
	payload := access_token.AuthPayload{
		BasePayload: access_token.BasePayload{
			iss: 'ruoqi-v'
			sub: 'u1'
			exp: now - 1
			nbf: now - 3600
			iat: now - 3600
			jti: 'j1'
		}
	}
	token := access_token.generate(algorithm, payload)!
	assert access_token.verify(algorithm, token) == false
}
