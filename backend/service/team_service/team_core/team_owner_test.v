module team_core

fn test_platform_team_has_no_tenant() {
	validate_team_owner('platform', '')!
	validate_team_owner('platform', 'tenant-id') or {
		assert err.msg() == 'tenant_id must be empty for platform team'
		return
	}
	assert false
}

fn test_tenant_team_requires_tenant() {
	validate_team_owner('tenant', 'tenant-id')!
	validate_team_owner('tenant', '') or {
		assert err.msg() == 'tenant_id is required for tenant team'
		return
	}
	assert false
}

fn test_team_rejects_unknown_owner_type() {
	validate_team_owner('workspace', '') or {
		assert err.msg() == "owner_type must be 'platform' or 'tenant'"
		return
	}
	assert false
}
