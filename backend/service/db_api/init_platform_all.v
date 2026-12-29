module db_api

import veb
import log
import orm
import common.api
import model { Context }
import model.schema_platform
import adapter.dbpool

fn (app &Database) init_platform_tables(mut pool dbpool.DatabasePoolable) ! {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')

	mut db, conn := pool.acquire() or { return error('Failed to acquire connection: ${err}') }
	defer {
		pool.release(conn) or { log.warn('Failed to release connection ${@LOCATION}: ${err}') }
	}

	sql db {
		create table schema_platform.PfMenu
		create table schema_platform.PfApi
		create table schema_platform.PfConfig
		create table schema_platform.PfDictionary
		create table schema_platform.PfDictionaryDetail
		create table schema_platform.PfProduct
		create table schema_platform.PfPortal
		create table schema_platform.PfPlan
		create table schema_platform.PfPlanPrice
	} or {
		if !err.msg().contains('already exists') {
			return error('error creating table: ${err}')
		}
	}
	sql db {
		create table schema_platform.PfMarketListing
	} or {
		if !err.msg().contains('already exists') {
			return error('error creating market listing table: ${err}')
		}
	}
	ensure_platform_domain_columns(mut db) or {
		return error('error upgrading application domain schema: ${err}')
	}
	log.info('schema_platform init success')
	platform_upsert(db) or { return error('Failed to upsert seed data: ${err}') }
	log.info('schema_platform seed data success')

	return
}

@[description: '初始化平台服务数据库表。']
@[veb.OpenApiSummary('初始化平台服务数据库表')]
@['/init/init_platform'; get; veb.OpenApi('init_platform_metadata')]
pub fn (app &Database) init_platform(mut ctx Context) veb.Result {
	log.debug('${@METHOD}  ${@MOD}.${@FILE_LINE}')
	app.init_platform_tables(mut ctx.dbpool) or {
		return ctx.json(api.json_error(
			code: api.err_common_server
			msg:  'init_platform failed: ${err}'
		))
	}
	return ctx.json(api.json_success(data: 'Platform database init Successfull'))
}

fn (app &Database) init_platform_metadata(mut operation veb.OpenApiHandler) ! {
	operation.response[string](envelope: 'data')!
}

// ensure_platform_domain_columns 为旧数据库补充应用域目录字段。
// 初始建表不会改动已存在的表，因此这里按列幂等执行 ALTER TABLE。
fn ensure_platform_domain_columns(mut db orm.Connection) ! {
	column_names := [
		'domain_type',
		'built_in',
		'sort_no',
		'subscription_enabled',
		'access_enabled',
	]
	definitions := [
		'SMALLINT NOT NULL DEFAULT 1',
		'SMALLINT NOT NULL DEFAULT 0',
		'INTEGER NOT NULL DEFAULT 100',
		'SMALLINT NOT NULL DEFAULT 1',
		'SMALLINT NOT NULL DEFAULT 1',
	]
	for index, column in column_names {
		ensure_platform_column(mut db, 'pf_product', column, definitions[index])!
	}
	ensure_platform_column(mut db, 'pf_portal', 'built_in', 'SMALLINT NOT NULL DEFAULT 0')!
	ensure_platform_column(mut db, 'pf_portal', 'client_type', "VARCHAR(32) NOT NULL DEFAULT 'web'")!
}

fn ensure_platform_column(
	mut db orm.Connection,
	table string,
	column string,
	definition string
) ! {
	query := 'ALTER TABLE schema_platform.${table} ADD COLUMN ${column} ${definition}'
	db.execute(query) or {
		message := err.msg().to_lower()
		if message.contains('duplicate column') || message.contains('duplicate field')
			|| message.contains('already exists') {
			return
		}
		return error('${query}: ${err}')
	}
}
