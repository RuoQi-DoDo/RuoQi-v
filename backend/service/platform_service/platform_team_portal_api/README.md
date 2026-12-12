# 平台团队管理门户

平台运营者管理 Platform Team（平台团队）的入口。

## 业务边界

- 平台团队 CRUD、状态监控、成员与角色管理
- Platform Team 不绑定 Tenant，`tm_team.owner_type = platform`
- 与 `team_portal_api`（租户团队自服务）区分：后者只管理 `owner_type = tenant` 的 Tenant Team
- 平台团队默认只包含平台运营账号，外部账号不能通过 `team_id` 进入
