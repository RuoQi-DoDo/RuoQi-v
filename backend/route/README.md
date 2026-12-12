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
  base.v                  /base/* 只读共享基础数据
  identity.v              /iam 登录、profile、token、tenant access
  files.v                 FMS 受权只读
  messaging.v             Msg 运行时发送
  payments.v              Pay 受权只读

platform/
  team.v                  Platform Team
  system/
    users.v               平台用户
    permissions.v         平台角色、权限和 API Key
    menus.v               菜单
    settings.v            系统设置
    apis.v                API 注册
    dictionary.v          数据字典
    base.v                基础数据管理
    files.v               文件记录、标签与存储配置
    jobs.v                定时任务配置与日志
    messaging.v           邮件/短信提供商与日志
    payments.v            支付订单、退款与异常管理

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
Shared    → 跨平面公共能力，权限由具体接口控制
Internal  → 不属于前端工作台的内部运维入口
```

Tenant 是 Business 平面内的资源所有权范围；Team 是 Tenant 或 Platform 下的协作
范围。`system` 是 Platform 下的管理能力，不是所有共享 API 的容器。

基础数据已经拆分管理和只读入口：

```text
/platform/system/base/*   平台维护，realm=sys
/base/*                  各端只读，共用同一份基础数据
```

消息也已拆分：

```text
/platform/system/messaging/*   提供商和发送日志
/msg/sender/*                  受 RBAC 控制的共享运行时发送
```

定时任务归入 `/platform/system/jobs`，不向 Business 开放。

文件和支付也已拆分：

```text
/platform/system/files/*       完整文件管理与存储配置
/fms/*                         受 RBAC 控制的共享只读

/platform/system/payments/*    平台支付订单与退款管理
/pay/*                         受 RBAC 控制的共享只读
```

其余平台系统管理 API 仍保留现有 URL，后续再逐步收敛到 `/platform/system/*`。
