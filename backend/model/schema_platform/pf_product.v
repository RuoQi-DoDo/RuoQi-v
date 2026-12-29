module schema_platform

import time

@[comment: '应用域定义（平台内部域及 WMS/TMS/Mall 等业务系统）']
@[table: 'pf_product']
pub struct PfProduct {
pub:
	id                   string     @[comment: 'UUID'; immutable; primary; sql_type: 'CHAR(36)']
	product_code         string     @[comment: '应用域编码: platform/tenant/wms/tms/mall/erp'; sql_type: 'VARCHAR(64)']
	product_name         string     @[comment: '应用域显示名称: 平台域/租户域/仓储域/运输域/电商域/企业协同域'; sql_type: 'VARCHAR(255)']
	domain_type          u8         @[comment: '域类型: 0 平台内部域, 1 业务域'; default: 1; sql_type: 'smallint']
	built_in             u8         @[comment: '是否系统基础域: 0 否, 1 是；基础域不可停用/删除'; default: 0; sql_type: 'smallint']
	icon                 string     @[comment: '图标'; sql_type: 'VARCHAR(255)']
	sort_no              int        @[comment: '展示排序，越小越靠前'; default: 100; sql_type: 'integer']
	subscription_enabled u8         @[comment: '是否允许新租户订阅: 0 否, 1 是'; default: 1; sql_type: 'smallint']
	access_enabled       u8         @[comment: '是否允许租户访问: 0 否, 1 是'; default: 1; sql_type: 'smallint']
	status               u8         @[comment: '生命周期: 0 停用/规划中, 1 启用'; default: 1; sql_type: 'smallint']
	updater_id           ?string    @[comment: '修改者ID'; sql_type: 'CHAR(36)']
	updated_at           time.Time  @[comment: '修改日期'; sql_type: 'TIMESTAMP']
	creator_id           ?string    @[comment: '创建者ID'; immutable; sql_type: 'CHAR(36)']
	created_at           time.Time  @[comment: '创建日期'; immutable; sql_type: 'TIMESTAMP']
	del_flag             i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; sql_type: 'smallint']
	deleted_at           ?time.Time @[comment: '删除日期'; sql_type: 'TIMESTAMP']
}
