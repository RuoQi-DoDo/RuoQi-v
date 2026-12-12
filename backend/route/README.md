# Route 注册层

`route` 只负责把 Service Controller 暴露成 HTTP API，包含路由、认证中间件、
数据范围和 OpenAPI 标签。业务规则不放在这一层。

路由通过真实子目录和独立 V module 分组。`runtime` 提供 `AliasApp`、注册 helper、
OpenAPI 和根入口；各分组 module 只负责注册自己的 Controller。

## 分组

| 目录 | 内容 |
| --- | --- |
| `runtime/` | AliasApp、注册 helper、OpenAPI、健康入口 |
| `shared/` | Platform 和 Business 共同使用的运行时 API |
| `platform/` | 平台运营访问平面及系统管理入口 |
| `business/` | 外部账号的 Tenant、Tenant Team 和工作台上下文 |
| `internal/` | 数据库和 MCP 等内部运维入口 |

## 当前文件

```text
route_cfg.v
route_openapi_tags.v
route_openapi_test.v

runtime/
  app_struct.v
  register.v
  openapi.v
  index.v

shared/
  base.v                  /base/*
  identity.v              /iam 登录、profile、token、tenant access
  files.v                 FMS
  jobs.v                  Job
  messaging.v             Msg
  payments.v              Pay

platform/
  team.v                  Platform Team
  system/
    iam.v                 平台用户、平台角色、平台 API Key
    management.v          平台 API、菜单、字典、系统配置

business/
  tenant.v                Business 工作台上下文和 Tenant 自服务
  team.v                  Tenant Team

internal/
  database.v
  mcp.v
```

## 边界

```text
Platform  → realm=sys      → /platform/*
Business  → realm=external → /business/*
Shared    → 两个平面共用
Internal  → 不属于前端工作台的内部运维入口
```

Tenant 是 Business 平面内的资源所有权范围；Team 是 Tenant 或 Platform 下的协作
范围。`system` 是 Platform 下的管理能力，不是所有共享 API 的容器。

当前只完成目录和 module 分组，现有 API URL 保持不变。后续再逐步将平台系统管理
API 收敛到 `/platform/system/*`。
