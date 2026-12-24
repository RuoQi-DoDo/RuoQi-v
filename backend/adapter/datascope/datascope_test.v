module datascope

fn test_realm_scope_requires_valid_realm() {
	sc := ScopeContext{
		enabled_fields: [ScopeField.realm]
		realm:          ''
	}
	build_filters(&sc) or {
		assert err.msg().contains('valid realm')
		return
	}
	assert false
}

fn test_realm_scope_is_always_applied_for_root_user() {
	sc := ScopeContext{
		enabled_fields:   [ScopeField.tenant_id, ScopeField.realm]
		tenant_id:        'tenant-1'
		realm:            'platform'
		svc_sys_role_ids: ['*']
	}
	filters := build_filters(&sc)!
	assert filters.len == 1
	assert filters[0].field == 'realm'
}

fn test_multi_scope_includes_realm_and_tenant() {
	sc := ScopeContext{
		enabled_fields: [ScopeField.tenant_id, ScopeField.realm]
		tenant_id:      'tenant-1'
		realm:          'external'
	}
	filters := build_filters(&sc)!
	assert filters.len == 2
	assert filters[0].field == 'tenant_id'
	assert filters[1].field == 'realm'
}
