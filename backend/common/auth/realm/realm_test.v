module realm

fn test_realm_normalize() {
	assert normalize('') == external
	assert normalize('platform') == platform
	assert normalize('external') == external
	assert normalize('unknown') == 'unknown'
}

fn test_realm_validation() {
	assert is_valid(platform)
	assert is_valid(external)
	assert !is_valid('')
	assert !is_valid('admin')
	assert is_platform(platform)
	assert !is_platform(external)
	assert is_external(external)
	assert !is_external(platform)
}
