// ==============================================================================
// verification.v — 无状态 OTP / 图形验证码 token
//
// token 采用两段式 HMAC-SHA256 格式：
//   BASE64URL(payload) "." BASE64URL(HMAC(secret, payload "." answer))
//
// 答案不进入 token；服务端仅保存已经成功使用的 nonce，保证一次有效。
// ==============================================================================
module verification

import common.crypt
import crypto.hmac
import crypto.rand as crypto_rand
import crypto.sha256
import encoding.base64
import json2 as json
import sync
import time

const token_version = 1
const token_secret_bytes = 32

pub enum Purpose {
	otp
	captcha
}

struct TokenPayload {
pub:
	version int    @[json: 'v']
	purpose string @[json: 'p']
	expires i64    @[json: 'exp']
	nonce   string @[json: 'nonce']
}

// Service signs verification tokens with a process-local secret and tracks
// successfully consumed nonces until they expire.
@[heap]
pub struct Service {
	secret []u8
mut:
	mu   &sync.Mutex = sync.new_mutex()
	used map[string]i64
}

// new_service creates an independent verification-token service. The random
// secret is intentionally process-local, so restarting the service invalidates
// all outstanding OTP and captcha tokens.
pub fn new_service() !&Service {
	return &Service{
		secret: crypto_rand.bytes(token_secret_bytes)!
	}
}

fn (mut service Service) issue(purpose Purpose, answer string, ttl_seconds int) !string {
	if answer == '' {
		return error('verification: answer must not be empty')
	}
	if ttl_seconds <= 0 {
		return error('verification: ttl must be positive')
	}
	payload := TokenPayload{
		version: token_version
		purpose: purpose.str()
		expires: time.now().unix() + ttl_seconds
		nonce:   base64.url_encode(crypto_rand.bytes(24)!)
	}
	payload_b64 := base64.url_encode_str(json.encode(payload))
	signature := service.signature('${payload_b64}.${answer}')
	return '${payload_b64}.${base64.url_encode(signature)}'
}

fn (mut service Service) verify(token string, purpose Purpose, answer string) bool {
	parts := token.split('.')
	if parts.len != 2 {
		return false
	}
	payload := json.decode[TokenPayload](base64.url_decode_str(parts[0])) or { return false }
	if payload.version != token_version || payload.purpose != purpose.str() {
		return false
	}
	if payload.expires <= time.now().unix() {
		return false
	}

	expected := base64.url_encode(service.signature('${parts[0]}.${answer}'))
	if !crypt.constant_time_equal(parts[1], expected) {
		return false
	}
	return service.consume(payload.nonce, payload.expires)
}

fn (service &Service) signature(message string) []u8 {
	return hmac.new(service.secret, message.bytes(), sha256.sum, sha256.block_size)
}

fn (mut service Service) consume(nonce string, expires i64) bool {
	now := time.now().unix()
	service.mu.lock()
	defer { service.mu.unlock() }
	service.remove_expired_locked(now)
	if nonce in service.used {
		return false
	}
	service.used[nonce] = expires
	return true
}

fn (mut service Service) remove_expired_locked(now i64) {
	mut expired := []string{}
	for nonce, expires in service.used {
		if expires <= now {
			expired << nonce
		}
	}
	for nonce in expired {
		service.used.delete(nonce)
	}
}
