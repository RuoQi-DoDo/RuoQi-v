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
| 商业运营 | `/platform/tenant/:itemId` |
| WMS 管理 | `/platform/wms/:sectionId` |

- `sectionId` 来自 `system_settings_dialog.dart` 的板块 ID。
- `pageRouteId` 使用可读、稳定的英文语义段，例如
  `/platform/system/settings/general`。
- 原型导出的随机页面 ID 只用于内部组件映射，不属于有效路由。
- `itemId` 来自 `operations_nav.dart` 的 `OperationsNavItem.id`。财务、发票板块：

| 页面 | 路由 |
| --- | --- |
| 客户余额 | `/platform/tenant/balance` |
| 客户余额流水 | `/platform/tenant/balance-ledger` |
| 余额调整 | `/platform/tenant/balance-adjustment` |
| 收款确认 | `/platform/tenant/receipt-confirmation` |
| 收款账单 | `/platform/tenant/recharge-billing` |
| 付款审核 | `/platform/tenant/payout-review` |
| 批量付款 | `/platform/tenant/batch-payment` |
| 付款账单 | `/platform/tenant/payout-billing` |
| 客户卡包 | `/platform/tenant/customer-card-wallet` |
| 开票审核 | `/platform/tenant/invoice-review` |
| 开票记录 | `/platform/tenant/invoice-records` |
| 收款策略 | `/platform/tenant/collection-rules` |
| 付款策略 | `/platform/tenant/payout-rules` |
| 开票策略 | `/platform/tenant/invoice-rules` |

财务管理菜单分为两组：

- `客户资金`：客户余额、客户余额流水、余额调整
- `外部收支`：客户卡包、收款确认、收款账单、付款审核、批量付款、付款账单、收款策略、付款策略

申请开票位于“开票记录”页的子视图中，可通过页头“申请开票”按钮进入；
旧地址 `/platform/tenant/invoice-apply` 会兼容打开该子视图。
旧地址 `/platform/tenant/payment-rules` 会兼容打开“收款策略”。
退款策略已合并到“付款策略”，旧地址 `/platform/tenant/refund-rules` 会兼容打开“付款策略”。
退款作为“付款账单 / 付款审核”中的一种业务类型，不再单独设置菜单。
旧地址 `/platform/tenant/refund-billing` 会兼容打开“付款账单”，
旧地址 `/platform/tenant/refund-management` 会兼容打开“付款账单”的申请退款子视图，
旧地址 `/platform/tenant/refund-review` 会兼容打开“付款审核”。
旧地址 `/platform/tenant/receipt-review` 会兼容打开“收款确认”。

- `sectionId` 对应 WMS 的 `rules`、`outbound`、`inbound` 和
  `in-warehouse`。

完整系统管理页面路由如下：

| 板块 | 页面 | 路由 |
| --- | --- | --- |
| 设置 | 通用 | `/platform/system/settings/general` |
| 设置 | 本地化 | `/platform/system/settings/localization` |
| 设置 | 编码规则 | `/platform/system/settings/encoding-rules` |
| 设置 | 验证消息 | `/platform/system/settings/verification-messages` |
| 设置 | 身份认证 | `/platform/system/settings/login-registration` |
| 用户 | 用户 | `/platform/system/users/users` |
| 用户 | 角色 | `/platform/system/users/roles` |
| 权限 | 权限 | `/platform/system/permissions/permissions` |
| 菜单 | 菜单 | `/platform/system/menus/menus` |
| 基础 | 世界地理规划 | `/platform/system/basic/world-geo` |
| 基础 | 地区&国家 | `/platform/system/basic/regions-countries` |
| 基础 | UTC | `/platform/system/basic/utc` |
| 基础 | 时区数据库 | `/platform/system/basic/timezone-database` |
| 基础 | 货币 | `/platform/system/basic/currency` |
| 基础 | 汇率 | `/platform/system/basic/exchange-rate-history` |
| 渠道 | 身份渠道 | `/platform/system/channels/identity-auth` |
| 渠道 | 电子邮件 | `/platform/system/channels/email` |
| 渠道 | 短信渠道 | `/platform/system/channels/sms` |
| 渠道 | OTT渠道 | `/platform/system/channels/ott-messages` |
| 渠道 | 支付渠道 | `/platform/system/channels/payment` |
| 渠道 | 付款渠道 | `/platform/system/channels/payout-channel` |
| 渠道 | 时区渠道 | `/platform/system/channels/timezone-channel` |
| 渠道 | 汇率渠道 | `/platform/system/channels/exchange-rate-channel` |
| 渠道 | 税率合规渠道 | `/platform/system/channels/tax-compliance-channel` |
| 渠道 | 翻译渠道 | `/platform/system/channels/translation-channel` |
| 渠道 | OCR渠道 | `/platform/system/channels/ocr-channel` |
| 渠道 | AI渠道 | `/platform/system/channels/ai-channel` |
| 渠道 | 推送渠道 | `/platform/system/channels/push-channel` |
| 渠道 | Webhook | `/platform/system/channels/webhook` |
| 渠道 | 地理编码渠道 | `/platform/system/channels/geocoding-channel` |
| 渠道 | 物流渠道 | `/platform/system/channels/logistics-channel` |
| 渠道 | 电商平台集成渠道 | `/platform/system/channels/ecommerce-platform-channel` |
| 渠道 | ERP/CRM系统渠道 | `/platform/system/channels/erp-crm-channel` |
| 渠道 | 其他渠道 | `/platform/system/channels/external-channels` |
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

旧地址 `/platform/system/settings/email`、`/platform/system/settings/sms`、
`/platform/system/settings/ott-messages`、`/platform/system/settings/payment`、
`/platform/system/settings/auth-login`、`/platform/system/settings/external-channels`
会兼容重定向到对应的 `/platform/system/channels/...` 地址。
旧 `/platform/system/channels/auth-login` 和
`/platform/system/channels/sso-channel` 会重定向到“身份渠道”。
