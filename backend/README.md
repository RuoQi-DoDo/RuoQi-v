```
0	无效 / 禁止 / 停用 / 不可用
1	有效 / 允许 / 启用 / 可用
```

## 领域关系

Tenant 统一称为 **租户**。租户是商户账户、应用所有权和商业能力的边界；
Team 统一称为 **团队**，是成员协作和权限管理的工作单元，分为平台团队和租户团队。

### 唯一所有权链

```text
Platform
├── 应用定义目录
└── Platform Team（平台团队）
    └── 平台运营账号成员、角色、部门、岗位

Account（账号）
└── 拥有 Tenant（租户，且每个租户只有一个所有者账号）
    ├── 订阅 Application（应用）
    └── 拥有 Tenant Team（租户团队）
        ├── 使用租户已订阅并分配给团队的应用
        └── 拥有团队成员、角色、部门、岗位和业务项目
```

必须遵守以下规则：

- 一个 Account 可以拥有多个 Tenant。
- 每个 Tenant 必须且只能有一个所有者 Account。
- Tenant 的所有者通过 `tn_tenant.owner_id` 表达，不使用门户成员关系代替所有权。
- Tenant 拥有应用订阅，Team 不拥有订阅，只能使用父租户已订阅并分配的应用。
- 一个 Tenant 可以拥有多个 Tenant Team。
- Platform 可以拥有多个 Platform Team。
- Team 使用 `owner_type` 区分 `platform` 和 `tenant`。
- Platform Team 的 `tenant_id` 为空；Tenant Team 的 `tenant_id` 必填。
- 每个 Team 只能有一个所有者类型，不能同时属于 Platform 和 Tenant。
- Account 可以加入任意 Tenant 下的 Tenant Team，加入团队不会获得该 Tenant 的所有权。
- Account 在其它租户的团队中只拥有该团队授予的成员角色，不能访问父租户的订阅、账单和其它团队。
- Platform Team 默认只包含平台运营账号；外部账号不能通过团队 ID 进入平台团队。

### 成员关系

```text
Account ── owns ────────> Tenant
Platform ── owns ───────> Platform Team
Tenant  ── owns ────────> Tenant Team
Account ── membership ──> Tenant Team  （可跨 Tenant）
Tenant  ── subscription > Application
Tenant Team ── assignment ──> Application
```

租户所有者管理自己的租户时使用 Tenant 所有权校验；账号使用其它租户的
Team 时只使用团队成员校验。两类授权互不继承，也互不放大。

### 核心数据模型

| 概念 | 当前表/模型 | 说明 |
| --- | --- | --- |
| Account | `iam_user` | 全局登录账号；当前表名保留 `user`，语义按账号处理 |
| Tenant | `tn_tenant` | 租户/商户账户，`owner_id` 指向唯一所有者账号 |
| Application domain | `pf_product` | 应用域/系统目录，如仓储域 WMS、电商域 Mall |
| Portal | `pf_portal` | 应用域下的账号、权限与客户端入口 |
| Market listing | `pf_market_listing` | 应用市场发布项，关联 `pf_product`，不关联门户 |
| Tenant product subscription | `tn_subproduct` | 租户订阅产品后的实例 |
| Tenant app subscription | `tn_subapp` | 租户在产品实例下开通应用模块后的实例 |
| Portal instance | `tn_subportal` | 租户门户实例，绑定 `tenant_id` 和 `team_id` |
| Team | `tm_team` | 通过 `owner_type` 区分平台团队和租户团队 |
| Team member | `tm_member` | `principal_type` 区分平台运营账号和外部账号 |
| Team role | `tm_role` | 团队内角色 |
| Team application | 团队应用分配 | 团队只能使用父租户已订阅并分配的应用 |

### 路由平面

路由先区分访问平面，再区分租户和团队资源范围：

```text
/platform/*          平台运营人员，管理平台应用、租户和团队
/business/*          外部账号和商户工作台
/business/contexts   当前账号拥有的租户和已加入的团队
/business/tenants/*  当前账号拥有的租户及其订阅、账单、成员和配置
/platform/teams/*    平台运营账号管理的平台团队
/business/tenants/teams/*  租户团队（X-Tenant-ID 选择租户）
/{domain}/*          进入 TMS、WMS、Mall 等应用后的业务接口
```

### Business 与 Tenant 的关系

`Business` 是外部账号的产品和访问平面，不是领域实体、数据表或服务名称：

```text
Business（访问平面）
├── /business/contexts
├── /business/tenants/*
└── /business/tenants/teams/*
```

`Tenant` 是 Business 平面内的资源所有权边界；`Team` 是 Tenant 或 Platform 下的
协作边界。后端服务、模型、字段和响应对象使用 Tenant/Team 命名，只有 URL 前缀和
OpenAPI 顶层分组保留 Business：

应用目录中的 `tenant`（租户域）用于统一归组 `business-pc` 的租户工作台和
平台侧商业运营；它描述应用归属，不替代这里的 `Business` 路由访问平面。

| 名称 | 含义 | 是否领域实体 |
| --- | --- | --- |
| Business | 外部账号访问平面和产品入口 | 否 |
| Tenant | 租户/商户账户，拥有订阅和租户团队 | 是 |
| Tenant Team | Tenant 下的团队 | 是 |

例如 `/business/contexts` 由 `tenant_service/tenant_portal` 实现，返回 Tenant 和
Tenant Team，不创建 Business 模型。

`/business/tenants/*` 必须校验 `tn_tenant.owner_id == current_account_id`。
`/platform/teams/*` 必须使用平台运营账号和平台团队权限。
`/business/tenants/teams/*` 必须校验当前账号是团队成员，或当前账号拥有该团队所属租户。

Tenant Team 的具体操作通过 `teamId` 或 `X-Team-ID` 选择团队；服务端必须校验：

- 目标团队的 `owner_type = tenant`；
- 目标团队所属租户与 `X-Tenant-ID` 一致；
- 当前账号是该团队所有者租户的唯一所有者，或是该团队成员；
- Team 管理员的 API scope 只从当前团队角色计算，不能复用其它团队的角色。

平台团队的 `owner_type = platform`，不参与 Tenant Team 的成员和 scope 计算。

### 数据表前缀

```text
pf_*   平台目录和应用定义
tn_*   租户、租户订阅和门户实例
tm_*   团队、团队成员、角色、部门、岗位和权限
```

`team_id` 指向 `tm_team.id`，`tenant_id` 指向 `tn_tenant.id`。禁止继续新增
`workspace`、`ws_*` 或 `workspace_id` 等第二套业务术语。

### 账号 realm

JWT payload 携带已签名的 `realm`：

```text
platform  平台运营账号，可访问 /platform/*
external  外部账号，可访问 /business/*
```

平台团队和管理路由要求 `realm=platform`；租户所有者、Tenant Team 和门户成员接口要求
`realm=external`。realm 不能由 Header 或请求体覆盖。

所有认证后的平台、商业和共享路由都启用 `datascope` 的 `realm` 过滤；
查询 `IamUser` 时 ORM 自动追加当前账号域条件。平台超级管理员可以跨租户/团队，
但不能绕过 realm 边界。

平台 RBAC 使用独立模型：

```text
iam_platform_role
iam_platform_user_role
iam_platform_role_api
iam_platform_role_menu
```

`platform_super_admin` 只在 `realm=platform` 的权限计算中映射为 `all`。外部账号始终使用
`tm_member_role` 和 `tm_role_api`，不会进入平台 RBAC 链。

## 项目架构：Hexagonal DDD

### 命名后缀

| 后缀        | 所属层  | 说明                                             |
| ----------- | ------- | ------------------------------------------------ |
| `*_handler` | Handler | 接收请求/返回响应，校验参数/鉴权，不包含业务逻辑 |
| `*_dto`     | DTO     | 应用层数据传输对象，用例输入/输出模型            |
| `*_domain`  | Domain  | 核心业务规则，实体/值对象/领域服务               |
| `*_parts`   | Ports   | 抽象接口定义（依赖反转），只定义方法签名         |
| `*_repo`    | Adapter | Ports 的具体实现，实际操作 DB/缓存/MQ            |
| `*_service` | Service | 应用用例层，协调业务流程、事务、日志             |

### 分层调用关系

```
┌─────────────────────────────────────┐
│          Handler                    │
│  - 接收请求 / 返回响应                 │
│  - 校验参数 / 鉴权                    │
│  - 调用 Application Service          │
│  - 不包含业务逻辑                      │
└───────────────┬─────────────────────┘
                │ 调用
                ▼
┌─────────────────────────────────────┐
│   Application Service               │
│  - 协调业务流程                       │
│  - 调用 Domain（核心业务逻辑）         │
│  - 处理事务 / 日志 / 异常              │
│  - 调用基础设施服务（MQ、外部 API）     │──────────┐
└───────────────┬─────────────────────┘          │
                │ 调用                            │
                ▼                                │
┌─────────────────────────────────────┐          │
│          Domain                     │          │
│  - 核心业务逻辑                       │          │
│    • 实体 / 值对象                    │         │
│    • 聚合根 / 聚合边界                 │         │
│    • 领域服务（复杂逻辑）               │         │
│  - 定义 Repository 接口               │         │
│  - 只依赖接口，不关心实现               │         │
│  - 完全专注业务规则                    │         │
└───────────────┬─────────────────────┘         │
                │ 实现依赖                        │
                ▼                               │
┌─────────────────────────────────────┐         │
│          Infra/Adapters             │◀────────┘
│  - 实现 Repository 接口              │
│  - 实际操作 DB / 缓存 / MQ            │
│  - 提供 Application/Domain 调用      │
│  - 对领域逻辑透明                     │
│  - 提供非业务相关服务（邮件、外部 API）  │
└─────────────────────────────────────┘
```

## 项目结构

```text
v_project/
├── main/                           # 程序入口层（Composition Root）
│   └── main.v                      # 程序启动、依赖注入、初始化模块
│
├── routes/                         # 路由注册层（HTTP / gRPC / CLI 映射）
│   ├── user_routes.v               # 用户模块路由
│   ├── auth_routes.v               # 认证模块路由
│   └── openapi_routes.v            # API 文档路由
│
├── model/                          # 数据结构定义（Infra Schema）
│   ├── db/                         # 数据库结构体（ORM 映射）
│   │   └── user_db_struct.v
│   ├── request/                    # 外部请求载体（第三方 API 输入）
│   └── response/                   # 外部响应载体（第三方 API 输出）
│
├── dto/                            # Application DTO（用例输入/输出模型）,和 service 层对应
│   ├── user/                       # 用户模块 DTO
│   │   ├── create_user_dto.v       # 创建用户请求/响应
│   │   ├── update_user_dto.v       # 更新用户请求/响应
│   │   └── user_response_dto.v     # 用户查询响应 DTO
│   ├── product/                    # 商品模块 DTO
│   │   ├── create_product_dto.v
│   │   └── product_response_dto.v
│   └── tenant/                     # 租户模块 DTO
│       ├── create_tenant_dto.v
│       └── tenant_response_dto.v
│
├── handler/                        # 接口适配层（Interface Adapter）
│   ├── http/                       # HTTP Handler / Controller, 一个文件对应一个模块
│   │   ├── user_handler.v          # 用户模块所有 HTTP 接口
│   │   ├── product_handler.v       # 商品模块所有 HTTP 接口
│   │   ├── tenant_handler.v        # 租户模块所有 HTTP 接口
│   │   └── openapi_handler.v       # API 文档页面处理器
│   └── grpc/                       # gRPC Handler
│
├── service/                        # Application Use Cases（应用服务层）
│   ├── user/                       # 用户业务用例协调器
│   │   ├── create_user_service.v
│   │   ├── update_user_service.v
│   │   └── user_response_service.v
│   ├── product/                    # 商品业务用例协调器
│   │   ├── create_product_service.v
│   │   └── product_response_service.v
│   └── tenant/                     # 租户业务用例协调器
│       ├── create_tenant_service.v
│       └── tenant_response_service.v
│
├── domain/                         # Domain Layer（核心领域层）
│   ├── user/
│   │   ├── user.v                  # 用户实体 / 值对象
│   │   └── user_domain.v           # 用户领域服务（纯业务规则）
│   ├── product/
│   │   ├── product.v
│   │   └── product_domain.v
│   ├── tenant/
│   │   ├── tenant.v
│   │   └── tenant_domain.v
│
├── ports/                          # Port（抽象接口 / 依赖反转）
│   ├── user/
│   │   └── user_parts.v            # 用户接口模型, 定义repository需要实现的接口方法
│   ├── product/
│   │   └── product_parts.v
│   ├── tenant/
│   │   └── tenant_parts.v
│
├── adapter/                       # Adapter（Infra 引入外部系统）
│   ├── repository/                 # Ports 的具体实现（Repository / Cache / MQ 等）,实现ports里面接口定义的方法(写实际的orm_sql函数)
│   │   ├── mysql_user_repo.v       # MySQL 实现 UserRepo
│   │   ├── pg_product_repo.v       # PostgreSQL 实现 ProductRepo
│   │   └── tenant_repo.v
│   ├── db/                         # 数据库适配器
│   │   ├── mysql_pool.v            # 实现mysql连接池
│   │   ├── pg_pool.v
│   │   └── tidb_pool.v
│   ├── redis/                      # Redis 缓存适配器
│   │   └── redis.v
│   ├── cache/                      # 缓存共有业务
│   │   └── tenant_cache.v
│   ├── http/                       # 外部 HTTP 服务适配器
│   │   └── external_api.v
│   └── mq/                         # 消息队列适配器
│       └── tenant_channel.v
│
├── static/                         # 运行时静态资源
│   ├── index.html                  # 首页
│   ├── styles.css                  # 公共样式
│   └── openapi/                    # API 文档查看器
│       ├── rapidoc.html            # RapiDoc  交互式文档 (GET /static/rapidoc)
│       ├── redoc.html              # Redoc    静态文档   (GET /static/redoc)
│       ├── stoplight_elements.html # Stoplight Elements 文档 (GET /static/sleapidoc)
│       └── scalar.html             # Scalar   API 文档   (GET /static/scalar)
│
├── common/                         # 通用基础库（非业务）
│   ├── auth/                       # 认证安全域
│   │   ├── access_token/           # 登录访问令牌 JWT
│   │   ├── api_token/              # API Token（AK/SK HMAC）
│   │   └── verification/           # OTP / 图形验证码
│   ├── crypt/                      # 常量时间比较、HMAC-SHA256
│   ├── encrypt/                    # 密码哈希等业务加密工具
│   ├── api/                        # API Response Builder
│   └── utils/                      # 基础工具函数
│
├── config/                         # 配置层
│   ├── loader.v                    # 配置文件加载
│   └── validator.v                 # 配置校验
│
├── etc/                            # 配置文件目录
│   ├── config.toml                 # 主配置文件
│   └── locales/                    # 语言资源目录
│
└── locale/                         # 国际化资源
│   ├── en.v
│   └── zh.v

```
