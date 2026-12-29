module schema_platform

import time

// 应用市场发布项关联应用域（pf_product），不关联 pf_portal。
// 门户决定用户从哪里进入系统；应用市场决定某个应用域是否以及如何对外发布。
@[comment: '应用市场发布项（来源为应用域，门户不参与发布）']
@[unique_key: 'product_id,listing_code']
@[table: 'pf_market_listing']
pub struct PfMarketListing {
pub:
	id           string     @[comment: 'UUID'; immutable; primary; sql_type: 'CHAR(36)']
	product_id   string     @[comment: '来源应用域ID → pf_product.id'; immutable; sql_type: 'CHAR(36)']
	listing_code string     @[comment: '市场发布编码: tospinomall/toswms/toserp/tos-express'; sql_type: 'VARCHAR(64)']
	listing_name string     @[comment: '应用市场展示名称'; sql_type: 'VARCHAR(255)']
	description  string     @[comment: '应用市场说明'; sql_type: 'VARCHAR(500)']
	access_type  u8         @[comment: '访问模式: 0 平台审核, 1 用户授权'; default: 0; sql_type: 'smallint']
	sort_no      int        @[comment: '展示排序，越小越靠前'; default: 100; sql_type: 'integer']
	status       u8         @[comment: '0 已下架/未发布, 1 已发布'; default: 1; sql_type: 'smallint']
	updater_id   ?string    @[comment: '修改者ID'; sql_type: 'CHAR(36)']
	updated_at   time.Time  @[comment: '修改日期'; sql_type: 'TIMESTAMP']
	creator_id   ?string    @[comment: '创建者ID'; immutable; sql_type: 'CHAR(36)']
	created_at   time.Time  @[comment: '创建日期'; immutable; sql_type: 'TIMESTAMP']
	del_flag     i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; sql_type: 'smallint']
	deleted_at   ?time.Time @[comment: '删除日期'; sql_type: 'TIMESTAMP']
}
