# 团队服务

团队协作的服务模块（HTTP + RPC），承载 Tenant Team（租户团队）管理门户。

## 在架构中的位置

```
team_portal_api → 外部用户主入口 → 查看租户团队列表 → 进入团队 → 使用应用
```

## 业务范围

- Tenant Team CRUD、应用分配、成员与权限管理
- Tenant Team 必须绑定一个租户，`tm_team.owner_type = tenant`
- 默认团队：外部用户注册时自动创建，绑定宿主租户
- 不执行具体业务操作（实际使用跳转到域内角色门户）

## 子门户

| 目录 | 用户 |
|---|---|
| `team_portal_api` | 外部用户（团队管理员和成员） |
