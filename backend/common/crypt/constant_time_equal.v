// ==============================================================================
// constant_time_equal.v — 常量时间字符串比较
//
// 用于比较签名、MAC 等敏感字符串，避免通过响应耗时差异泄露匹配长度。
// ==============================================================================
module crypt

pub fn constant_time_equal(a string, b string) bool {
	mut diff := a.len ^ b.len
	max_len := if a.len > b.len { a.len } else { b.len }
	for i in 0 .. max_len {
		a_char := if i < a.len { a[i] } else { u8(0) }
		b_char := if i < b.len { b[i] } else { u8(0) }
		diff |= int(a_char) ^ int(b_char)
	}
	return diff == 0
}
