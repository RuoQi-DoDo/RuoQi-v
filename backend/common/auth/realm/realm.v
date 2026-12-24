module realm

// 账号域是登录身份的安全边界，不是租户或组织。
// platform 用于平台运营账号；external 用于非平台运营账号（包括商业用户、普通会员等）。
pub const platform = 'platform'
pub const external = 'external'

pub fn normalize(value string) string {
	return if value == '' { external } else { value }
}

pub fn is_valid(value string) bool {
	return value == platform || value == external
}

pub fn is_platform(value string) bool {
	return value == platform
}

pub fn is_external(value string) bool {
	return value == external
}
