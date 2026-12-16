module db_api

import veb
import log
import common.api
import model { Context }
import model.schema_team
import adapter.dbpool

fn (app &Database) init_team_tables(mut pool dbpool.DatabasePoolable) ! {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	mut db, conn := pool.acquire() or { return error('Failed to acquire connection: ${err}') }
	defer {
		pool.release(conn) or { log.warn('Failed to release connection ${@LOCATION}: ${err}') }
	}

	sql db {
		create table schema_team.TmTeam
		create table schema_team.TmRole
		create table schema_team.TmMember
		create table schema_team.TmMemberRole
		create table schema_team.TmRoleApi
		create table schema_team.TmRoleMenu
		create table schema_team.TmDepartment
		create table schema_team.TmPosition
	} or {
		if !err.msg().contains('already exists') {
			return error('error creating table: ${err}')
		}
	}
	log.info('schema_team init success')
	team_upsert(db) or { return error('Failed to upsert seed data: ${err}') }
	log.info('schema_team seed data success')

	return
}

@[description: '初始化团队数据库表。']
@[veb.OpenApiSummary('初始化团队数据库表')]
@['/init/init_team'; get; veb.OpenApi('init_team_metadata')]
pub fn (app &Database) init_team(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.init_team_tables(mut ctx.dbpool) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'init_team failed: ${err}'
		))
	}
	return ctx.json(api.json_success(data: 'Team database init Successfull'))
}

fn (app &Database) init_team_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[string](envelope: 'data')!
}
