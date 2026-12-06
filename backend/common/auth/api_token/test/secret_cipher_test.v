// ==============================================================================
// secret_cipher_test.v — API Token Secret Key 加解密测试
// 对应 secret_cipher.v：encrypt_secret / decrypt_secret
// ==============================================================================
module test

import common.auth.api_token

// ---- roundtrip --------------------------------------------------------------

fn test_secret_cipher_roundtrip() {
	sk := 'sk-0123456789abcdef'
	encrypt_key := 'test-master-key'
	encrypted := api_token.encrypt_secret(sk, encrypt_key)!
	assert encrypted != ''
	assert encrypted != sk
	assert api_token.decrypt_secret(encrypted, encrypt_key)! == sk
}

fn test_secret_cipher_long_sk() {
	sk := 'sk-${`A`.repeat(128)}'
	encrypt_key := 'long-key-test'
	encrypted := api_token.encrypt_secret(sk, encrypt_key)!
	assert api_token.decrypt_secret(encrypted, encrypt_key)! == sk
}

// ---- error paths ------------------------------------------------------------

fn test_secret_cipher_wrong_key() {
	sk := 'sk-secret-value-12345'
	encrypted := api_token.encrypt_secret(sk, 'key-a')!
	// 用错误密钥解密，结果不应匹配
	result := api_token.decrypt_secret(encrypted, 'key-b')!
	assert result != sk
}

fn test_secret_cipher_too_short() {
	_ := api_token.decrypt_secret('short', 'any-key') or {
		assert true
		return
	}
	assert false, 'decrypt_secret should fail for too-short ciphertext'
}

fn test_secret_cipher_invalid_base64() {
	_ := api_token.decrypt_secret('!!!not-valid-base64!!!', 'key') or {
		assert true
		return
	}
	assert false, 'decrypt_secret should fail for invalid base64'
}
