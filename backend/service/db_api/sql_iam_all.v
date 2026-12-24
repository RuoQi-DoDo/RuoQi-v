module db_api

import time
import orm
import model.schema_iam

pub fn iam_upsert(db orm.Connection) ! {
	for item in iam_user() {
		sql db {
			upsert item into schema_iam.IamUser
		} or { return err }
	}
	for item in iam_platform_role() {
		sql db {
			upsert item into schema_iam.IamPlatformRole
		} or { return err }
	}
	for item in iam_platform_user_role() {
		sql db {
			upsert item into schema_iam.IamPlatformUserRole
		} or { return err }
	}
}

fn iam_user() []schema_iam.IamUser {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_iam.IamUser{ id: '00000000-0000-0000-0000-000000000001', realm: 'platform', username: 'admin', password: '$2a$10$3VG4yDmIBpMmNesQAtVXAenUMAif4BDvR/gHcqPv5vZAw7TmPHCZq', nickname: 'administrator', description: '平台所有者', home_path: '/dashboard', mobile: '', email: '', avatar: '/avatar', status: 1, updater_id: '', updated_at: t, creator_id: '', created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}

fn iam_platform_role() []schema_iam.IamPlatformRole {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_iam.IamPlatformRole{ id: '00000000-0000-0000-0000-000000000101', code: 'platform_super_admin', name: '平台超级管理员', description: '拥有平台管理面的全部权限', status: 1, updater_id: none, updated_at: t, creator_id: none, created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}

fn iam_platform_user_role() []schema_iam.IamPlatformUserRole {
	// vfmt off
	return [
		schema_iam.IamPlatformUserRole{ user_id: '00000000-0000-0000-0000-000000000001', role_id: '00000000-0000-0000-0000-000000000101' },
	]
	// vfmt on
}
