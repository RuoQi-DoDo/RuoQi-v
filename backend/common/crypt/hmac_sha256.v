// ==============================================================================
// hmac_sha256.v — HMAC-SHA256
// ==============================================================================
module crypt

import crypto.hmac
import crypto.sha256

// hmac_sha256 使用 key 对 message 计算 HMAC-SHA256，返回原始 32 字节。
pub fn hmac_sha256(key string, message string) []u8 {
	return hmac.new(key.bytes(), message.bytes(), sha256.sum, sha256.block_size)
}
