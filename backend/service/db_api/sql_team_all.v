module db_api

import time
import orm
import model.schema_team

pub fn team_upsert(db orm.Connection) ! {
	for item in tm_team() {
		sql db {
			upsert item into schema_team.TmTeam
		} or { return err }
	}
	for item in tm_role() {
		sql db {
			upsert item into schema_team.TmRole
		} or { return err }
	}
	for item in tm_member() {
		sql db {
			upsert item into schema_team.TmMember
		} or { return err }
	}
	for item in tm_member_role() {
		sql db {
			upsert item into schema_team.TmMemberRole
		} or { return err }
	}
	for item in tm_department() {
		sql db {
			upsert item into schema_team.TmDepartment
		} or { return err }
	}
	for item in tm_position() {
		sql db {
			upsert item into schema_team.TmPosition
		} or { return err }
	}
}

fn tm_team() []schema_team.TmTeam {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_team.TmTeam{ id: '00000000-0000-0000-0000-000000000001', owner_type: 'tenant', tenant_id: '00000000-0000-0000-0000-000000000001', name: '默认租户团队', description: '租户默认团队', status: 1, updater_id: '', updated_at: t, creator_id: '', created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}

fn tm_role() []schema_team.TmRole {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_team.TmRole{ id: '00000000-0000-0000-0000-000000000001', team_id: '00000000-0000-0000-0000-000000000001', name: '团队管理员', code: 'team_admin', description: '默认团队管理员角色', sort: 1, status: 1, updater_id: none, updated_at: t, creator_id: none, created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}

fn tm_member() []schema_team.TmMember {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_team.TmMember{ team_id: '00000000-0000-0000-0000-000000000001', principal_type: 'external_account', user_id: '00000000-0000-0000-0000-000000000001', joined_at: t, status: 1, updater_id: none, updated_at: t, creator_id: none, created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}

fn tm_member_role() []schema_team.TmMemberRole {
	// vfmt off
	return [
		schema_team.TmMemberRole{ team_id: '00000000-0000-0000-0000-000000000001', principal_type: 'external_account', user_id: '00000000-0000-0000-0000-000000000001', role_id: '00000000-0000-0000-0000-000000000001' },
	]
	// vfmt on
}

fn tm_department() []schema_team.TmDepartment {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_team.TmDepartment{ id: '00000000-0000-0000-0000-000000000001', team_id: '00000000-0000-0000-0000-000000000001', parent_id: '0', name: '默认部门', code: 'default', description: '系统默认部门', sort: 1, status: 1, updater_id: none, updated_at: t, creator_id: none, created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}

fn tm_position() []schema_team.TmPosition {
	t := time.parse('2027-01-01 00:00:00') or { time.now() }
	// vfmt off
	return [
		schema_team.TmPosition{ id: '00000000-0000-0000-0000-000000000001', team_id: '00000000-0000-0000-0000-000000000001', name: '默认岗位', code: 'default', description: '系统默认岗位', sort: 1, status: 1, updater_id: none, updated_at: t, creator_id: none, created_at: t, del_flag: 0, deleted_at: none },
	]
	// vfmt on
}
