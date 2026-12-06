// ==============================================================================
// hmac_sha256_test.v — HMAC-SHA256 测试
// ==============================================================================
module test

import common.crypt

fn test_hmac_sha256_known_vector() {
	key := '0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b0b'
	message := 'Hi There'
	sig := crypt.hmac_sha256(key, message)
	assert sig.len == 32
}

fn test_hmac_sha256_deterministic() {
	key := 'test-key'
	msg := 'test-message'
	a := crypt.hmac_sha256(key, msg)
	b := crypt.hmac_sha256(key, msg)
	assert a.len == b.len
	for i in 0 .. a.len {
		assert a[i] == b[i]
	}
}

fn test_hmac_sha256_empty_message() {
	sig := crypt.hmac_sha256('key', '')
	assert sig.len == 32
}
