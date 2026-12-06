// ==============================================================================
// constant_time_equal_test.v — 常量时间比较测试
// ==============================================================================
module test

import common.crypt

// ---- constant_time_equal ----------------------------------------------------

fn test_constant_time_equal_match() {
	assert crypt.constant_time_equal('abc', 'abc') == true
}

fn test_constant_time_equal_mismatch() {
	assert crypt.constant_time_equal('abc', 'abd') == false
}

fn test_constant_time_equal_diff_len() {
	assert crypt.constant_time_equal('abcdef', 'abc') == false
}
