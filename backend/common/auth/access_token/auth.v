// ==============================================================================
// auth.v — 认证会话 JWT 模块（替代 common/jwt）
//
// 对外 API 与原 common/jwt 完全一致：
//   AuthPayload                       — 认证 token 的 payload
//   generate(algorithm, payload) — 签发
//   verify(algorithm, token)     — 验证（含时间校验）
//   decode(token)                — 解析 payload（不验证签名）
// ==============================================================================
module access_token

// AuthPayload  嵌入 BasePayload（标准声明），追加认证业务字段。
pub struct AuthPayload {
	BasePayload
pub:
	client_ip string // 客户端 IP
	device_id string // 设备 ID
	realm     string @[default: 'external'] // 账号域：platform / external
}

// generate 签发认证 JWT access token。
pub fn generate(algorithm JwtAlgorithm, payload AuthPayload) !string {
	return sign_payload[AuthPayload](algorithm, payload)
}

// verify 完整校验认证 JWT access token（header / 签名 / 有效期）。
pub fn verify(algorithm JwtAlgorithm, token string) bool {
	_ := verify_and_decode[AuthPayload](algorithm, token) or { return false }
	return true
}

// decode 解析认证 JWT payload（不验证签名）。
// 调用方应先使用 verify 或 verify_and_decode 完成签名和时间校验。
pub fn decode(token string) !AuthPayload {
	return decode_payload[AuthPayload](token)
}
