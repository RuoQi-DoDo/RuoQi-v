module schema_platform

import time

// unique_key 说明：同一应用域下门户编码唯一，防止重复定义；
// 同一编码可跨应用域存在（如 Mall 和 WMS 各有 seller 门户）。
// portal_type 区分鉴权方式：
//   0 = platform  — 平台内部管理，仅供平台运营账号使用
//   1 = tn_member — 会员端，查 TnMember（用户↔租户↔产品↔门户）
//   2 = tm_member — 团队端，查 TmMember → TmRole（账号域↔团队↔角色）。
//       Platform Team 使用 platform_operator，Tenant Team 使用 external_account。
// client_type 区分同一应用域下的运行时客户端：web/pda/h5/app/miniapp。
@[comment: '门户定义表（seller/buyer/owner/admin 等）— 应用域下有哪些门户与客户端']
@[unique_key: 'product_id,portal_code']
@[table: 'pf_portal']
pub struct PfPortal {
pub:
	id          string     @[comment: 'UUID'; immutable; primary; sql_type: 'CHAR(36)']
	product_id  string     @[comment: '所属应用域ID'; sql_type: 'CHAR(36)']
	portal_code string     @[comment: '门户编码: seller/buyer/owner/admin'; sql_type: 'VARCHAR(64)']
	portal_name string     @[comment: '门户显示名称: Mall_买家端/店铺端等'; sql_type: 'VARCHAR(255)']
	portal_type u8         @[comment: '0 平台内部管理, 1 tn_member会员端, 2 tm_member业务端'; immutable; sql_type: 'smallint']
	built_in    u8         @[comment: '是否系统基础门户: 0 否, 1 是；基础门户不可停用/删除'; default: 0; sql_type: 'smallint']
	client_type string     @[comment: '客户端类型: web/pda/h5/app/miniapp'; sql_type: 'VARCHAR(32)']
	description string     @[comment: '门户描述'; sql_type: 'VARCHAR(500)']
	status      u8         @[comment: '0: 停用/无效 1: 正常/有效'; default: 1; sql_type: 'smallint']
	updater_id  ?string    @[comment: '修改者ID'; sql_type: 'CHAR(36)']
	updated_at  time.Time  @[comment: '修改日期'; sql_type: 'TIMESTAMP']
	creator_id  ?string    @[comment: '创建者ID'; immutable; sql_type: 'CHAR(36)']
	created_at  time.Time  @[comment: '创建日期'; immutable; sql_type: 'TIMESTAMP']
	del_flag    i8         @[comment: '删除标记，-1：已删除，0：未删除'; default: 0; sql_type: 'smallint']
	deleted_at  ?time.Time @[comment: '删除日期'; sql_type: 'TIMESTAMP']
}
