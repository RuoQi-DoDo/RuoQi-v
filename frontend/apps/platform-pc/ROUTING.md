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
| 系统管理 | `/platform/system/:sectionId/:pageId` |
| 租户运营 | `/platform/tenant/:itemId` |
| WMS 管理 | `/platform/wms/:sectionId` |

- `sectionId` 来自 `system_settings_dialog.dart` 的板块 ID。
- `pageId` 使用系统管理页面自己的稳定页面 ID。
- `itemId` 来自 `operations_nav.dart` 的 `OperationsNavItem.id`。
- `sectionId` 对应 WMS 的 `rules`、`outbound`、`inbound` 和
  `in-warehouse`。

控制台页面均为独立顶层路由。刷新深链接时会直接恢复目标控制台，而不是先回到
工作台。Flutter Web 若使用默认哈希 URL 策略，地址栏中的实际形式可能是
`/#/platform/tenant/role-permissions`。
