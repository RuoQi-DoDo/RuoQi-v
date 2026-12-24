# 业务端路由

业务端使用 `go_router`。根地址 `/` 会重定向到 `/business/workbench`。

## 页面路由

| 页面 | 路由 |
| --- | --- |
| 工作台 | `/business/workbench` |
| 我的订阅 | `/business/subscription` |
| 任务 | `/business/tasks` |
| 动态 | `/business/activity` |
| 团队 | `/business/team` |
| 订阅计费 | `/business/billing` |
| 本土化 | `/business/localization` |
| 密钥 | `/business/keys` |
| 多因素 | `/business/mfa` |
| 安全 | `/business/security` |
| 资质管理 | `/business/qualification` |
| 主题 | `/business/theme` |
| 个人档案 | `/business/profile` |
| 应用市场 | `/business/market` |

## 控制台路由

| 页面 | 路由 |
| --- | --- |
| 业务应用 | `/business/apps/:appId` |
| 团队管理 | `/business/team-manage/:tabRouteId/:teamId` |

团队管理的 `tabRouteId` 定义在 `team_management_page.dart`，应用 ID 来自
`businessConsoleApps`。控制台页面是独立顶层路由，刷新和深链接时不会依赖
之前的弹窗栈。

页面路径使用可读的英文语义段。只有指向具体业务实体时，末段才使用实体 ID，
例如 `/business/team-manage/projects/amie-mall`。

Flutter Web 若使用默认哈希 URL 策略，地址栏中的实际形式可能是
`/#/business/tasks`，路由语义与上表一致。

工作台展示已成功订阅并开通的应用与项目；应用市场用于申请订阅；“我的订阅”
管理订阅申请、续费、套餐变更与退订，“订阅计费”独立展示账单。
