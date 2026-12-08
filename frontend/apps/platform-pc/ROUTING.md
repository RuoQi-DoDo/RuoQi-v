# 平台端路由

平台端使用 `go_router`。根地址 `/` 会重定向到 `/platform/workbench`。

## 账户页面

| 页面 | 路由 |
| --- | --- |
| 工作台 | `/platform/workbench` |
| 任务 | `/platform/tasks` |
| 动态 | `/platform/activity` |
| 团队 | `/platform/team` |
| 本土化 | `/platform/localization` |
| 密钥 | `/platform/keys` |
| 多因素 | `/platform/mfa` |
| 安全 | `/platform/security` |
| 主题 | `/platform/theme` |
| 个人档案 | `/platform/profile` |

## 控制台页面

| 页面 | 路由 |
| --- | --- |
| 系统管理 | `/platform/system/:sectionId/:pageRouteId` |
| 租户运营 | `/platform/tenant/:itemId` |
| WMS 管理 | `/platform/wms/:sectionId` |

- `sectionId` 来自 `system_settings_dialog.dart` 的板块 ID。
- `pageRouteId` 使用可读、稳定的英文语义段，例如
  `/platform/system/settings/general`。
- 原型导出的随机页面 ID 只用于内部组件映射，不属于有效路由。
- `itemId` 来自 `operations_nav.dart` 的 `OperationsNavItem.id`。
- `sectionId` 对应 WMS 的 `rules`、`outbound`、`inbound` 和
  `in-warehouse`。

完整系统管理页面路由如下：

| 板块 | 页面 | 路由 |
| --- | --- | --- |
| 设置 | 通用 | `/platform/system/settings/general` |
| 设置 | 本地化 | `/platform/system/settings/localization` |
| 设置 | 电子邮件 | `/platform/system/settings/email` |
| 设置 | 编码规则 | `/platform/system/settings/encoding-rules` |
| 设置 | 短信 | `/platform/system/settings/sms` |
| 设置 | auth 登录 | `/platform/system/settings/auth-login` |
| 设置 | 验证消息 | `/platform/system/settings/verification-messages` |
| 用户 | 用户 | `/platform/system/users/users` |
| 用户 | 角色 | `/platform/system/users/roles` |
| 权限 | 权限 | `/platform/system/permissions/permissions` |
| 菜单 | 菜单 | `/platform/system/menus/menus` |
| 基础 | 世界地理规划 | `/platform/system/basic/world-geo` |
| 基础 | 地区&国家 | `/platform/system/basic/regions-countries` |
| 基础 | 导入地区 | `/platform/system/basic/import-regions` |
| 基础 | UTC | `/platform/system/basic/utc` |
| 基础 | 时区数据库 | `/platform/system/basic/timezone-database` |
| 基础 | 货币 | `/platform/system/basic/currency` |
| 基础 | 历史汇率 | `/platform/system/basic/exchange-rate-history` |
| 语言 | 多语言 | `/platform/system/localization/languages` |
| 语言 | 翻译 | `/platform/system/localization/translations` |
| 语言 | 导入 | `/platform/system/localization/import-translations` |
| 语言 | 导出 | `/platform/system/localization/export-translations` |
| 日志 | 验证日志 | `/platform/system/logs/verification-logs` |
| 日志 | 操作日志 | `/platform/system/logs/operation-logs` |
| 日志 | 登录日志 | `/platform/system/logs/login-logs` |
| 日志 | 支付日志 | `/platform/system/logs/payment-logs` |

控制台页面均为独立顶层路由。刷新深链接时会直接恢复目标控制台，而不是先回到
工作台。Flutter Web 若使用默认哈希 URL 策略，地址栏中的实际形式可能是
`/#/platform/tenant/role-permissions`。
