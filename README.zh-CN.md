# 若栖 (RuoQi)

> [English](README.md) | [中文](README.zh-CN.md)

RuoQi-V 是全栈 monorepo:后端基于 V 语言的 veb 框架开发,前端为 Flutter workspace(melos)。

## 项目结构

```
backend/    # V / Veb 后端
frontend/   # Flutter monorepo(melos workspace:4 个域 × app/pc + 共享包)
deploy/     # Docker / Podman 部署脚本
docs/       # 文档
example/    # 后端示例
```

## OpenAPI 文档

### 四种文档查看器

启动服务后，浏览器访问：

| 端点                                 | 查看器             | 特点                                  |
| ------------------------------------ | ------------------ | ------------------------------------- |
| `http://localhost:9009/static/rapidoc`      | RapiDoc            | 交互式调试、暗色主题、Schema 表格视图 |
| `http://localhost:9009/static/redoc`        | Redoc              | 三栏经典布局、搜索深度展开            |
| `http://localhost:9009/static/sleapidoc`    | Stoplight Elements | 现代化 UI、侧边栏导航、Try It 面板    |
| `http://localhost:9009/static/scalar`       | Scalar             | 现代化 UI、内置 API 测试、代码示例    |
| `http://localhost:9009/static/openapi.json` | OpenAPI 3.2 JSON | veb 从已注册路由实时生成的规范数据     |

Scalar 的浏览器构建已内置在
`backend/static/openapi/vendor/scalar-api-reference-1.88.1.js`，并通过
`/static/openapi/vendor/scalar-api-reference-1.88.1.js` 提供。打开 Scalar
不再需要从公共 CDN 下载 JavaScript。其余三个查看器仍使用各自的 CDN。

### 路由平面分面

四种查看器都支持 `?surface=` 参数；不传时显示完整文档。分面参数通过白名单映射到对应的
OpenAPI JSON：

| `surface` | 规范地址 | 内容 |
| --- | --- | --- |
| `all` | `/static/openapi.json` | 当前进程注册的完整路由，默认值 |
| `business` | `/static/openapi/business.json` | 商户工作台路由 + 共享的 `base`/`iam`/`fms`/`msg`/`pay` 路由；不包含 `platform` 和内部路由 |
| `shared` | `/static/openapi/shared.json` | 仅共享运行时路由 |
| `platform` | `/static/openapi/platform.json` | 仅平台端和任务路由 |
| `internal` | `/static/openapi/internal.json` | 仅内部数据库和 MCP 路由 |

对外提供商户端 API 文档时，可以直接分享：

```text
http://localhost:9009/static/rapidoc?surface=business
http://localhost:9009/static/redoc?surface=business
http://localhost:9009/static/sleapidoc?surface=business
http://localhost:9009/static/scalar?surface=business
```

首页导航将“商户 API”和“平台 API”拆成两个菜单。菜单标题直接打开对应分面的 Scalar
文档，下拉菜单中 Scalar 排在第一位，同时保留 RapiDoc、Redoc、Stoplight，打开时自动
带上对应的 `surface` 参数。

### 运行时 OpenAPI 规范

服务启动时会把当前条件编译分支实际注册的路由构造成 `veb.OpenApiDocument`，
因此 `/static/openapi.json` 不需要提前生成，增删路由会自动同步。四个查看器默认使用
该端点，也可以通过 `?surface=` 切换到预筛选的路由平面文档。

公开 API 层级和 JWT/AK-SK 安全方案通过 `backend/route/runtime/openapi.v` 中的强类型
`veb.OpenApiDocument` API 配置。父级标签在对应路由域旁声明，控制器标签写在控制器旁，
`veb` 只自动收集当前条件编译实际注册路由的标签。所有已注册接口都有说明，控制器会归入
显式的公开导航标签，不再直接暴露内部模块名。接口说明由各路由处理器上的
`@[description]` 提供，并通过 `@[veb.OpenApiSummary(...)]` 声明中文操作标题，
不会把内部 handler 函数名显示到文档中。当前接口会生成真实路径和标准的业务响应说明；
逐处理器的请求/响应 DTO 元数据通过 `@[veb.OpenApi(...)]` 关联到同文件 companion
方法，与 Handler 实现放在一起维护。

## 快速开始

### 环境要求

- **V 语言**: 0.5.3+（支持声明式 `veb` OpenAPI 元数据收集）
- **数据库**: MySQL 8.0+ / PostgreSQL 18+
- **缓存**: Redis 7.0+ (可选)

### 运行

```bash
cd backend

# 开发环境（热加载-指定配置)
v -d autofree -d trace_orm -d veb_livereload watch -o app run main/main.v -f etc/config_dev.toml

# 编译后运行
v -d autofree -prod -o app ./main
./app -f etc/config_dev.toml
```

> 默认端口: `9009`，启动后访问 `http://localhost:9009`

#### 单服务运行（微服务拆分）

路由按编译标志选择（对应表见 `backend/route/route_cfg.v`），直接用 `-d` 指定服务：

```bash
just run -d mcp                         # 基础资料服务：/base + /mcp
just run-ownership_checking -d fms      # 文件服务（单次运行，ownership + autofree）
just run -b amd64                       # amd64 watch 后端；默认使用 tcc
just run -gc vgc                        # 使用 V 自带 GC
just run-ownership_checking -d mcp -gc vgc
just build -d iam                        # 非 prod，tcc 编译到 backend/app
just build -b amd64 -gc vgc              # 额外 V 参数直接透传
just build-ownership_checking -d iam     # ownership/autofree + gc none
just build-prod -d platform              # 生产编译平台服务
just build-prod -d platform -b amd64
just build-prod-ownership_checking -d platform
just run                                # 不带服务名 = 单体（all，全部路由）
```

可选服务名：`all fms iam job mcms pay tenant platform mcp db`。

### 前端

```bash
cd frontend
flutter pub get
melos run run:app_miniapp    # 或任意 run:* 脚本,详见 frontend/README.md
```

前端完整的目录结构与命令见 [frontend/README.md](frontend/README.md)。
Flutter 和 Java 版本固定在根目录的 [mise.toml](mise.toml)（当前
Flutter `3.50.0`、Temurin 17），CI 从同一个文件读取 Flutter 版本。

### 后续拆分前端

前端以 git subtree 形式位于 `frontend/`(从 `RuoQi-flutter-ui` 导入)。
若 monorepo 过大需要拆回独立仓库,可保留完整历史:

```bash
git subtree split --prefix=frontend -b frontend-export
```

再将 `frontend-export` 分支推送到新仓库即可。

## TODO

- [x] HTTP1 (HTTP2 and HTTP3 future)
- [x] Logging Middleware
- [x] Authority Middleware (JWT + AK/SK)
- [x] CORS Middleware
- [x] Data permission middleware
- [x] Config Middleware
- [x] Database Connection Pool Middleware (MySQL, PostgreSQL)
- [x] locale
- [x] Multitenancy (tenant / subproduct / subportal / workspace isolation) [租户 → 应用 → 门户 → 空间]
- [x] OpenAPI: dispatcher-backed runtime document + typed DTO metadata
- [x] RBAC Permission Control

## 特性

- web框架：使用v标准库的 veb
- ORM：使用v标准库的 orm
- Database Connection Pool：数据库线程池，支持mysql和pgsql

## 租户权限

关系图:[Mermaid Live Editor](https://www.mermaidchart.com/play?utm_source=mermaid_live_editor&utm_medium=toggle#pako:eNqVkEFLwzAcxb9KyGHMQ5Gk3QalFjvEs8hu1kPWZm5Qk5J0DBm7iifBgyhevAqC3vTix3GK38JkTeo21oG55b33f_9fMoUJTyn04SDjk2RIRAF6BzEDctw_EyQfAolOYhjInCituMjoXsIzLvxwQPwBcXIqJGfgiIuCZMABnx8P85v7n7unr6v3YFdPhTE8VX3mMNRWdWVqQvvO_PZy_nj9_fwa9EVYyhFLBR-lf5YpoCxd4cL_4dJlL2_buDqqrkxpLkNUCpZoRRxx6azDqdNtxjDKc4BiuAMcJ1T_BxoKtnSZ_kxtYzW3sA-VsAkZ6UADMFzj4wqfuSrSo-S86mTIU9Ixz-hyzDOr3SrW2rLb8qKmCo0lFQu1fFJkFlaQrk3jKo2rtHUjw-ZatuU17sLs2qtnsrrci5mV2_tTIIckpz4QfMxSms6s1VmyaFIYXeKNMkO1RTUDbk2Pt1n3avtbNUXrC-DsF_G8OEo)

## Git 贡献提交规范

- 参考 [vue](https://github.com/vuejs/vue/blob/dev/.github/COMMIT_CONVENTION.md) 规范 ([Angular](https://github.com/conventional-changelog/conventional-changelog/tree/master/packages/conventional-changelog-angular))
  - feat 增加新功能
  - fix 修复问题/BUG
  - style 代码风格相关无影响运行结果的
  - perf 优化/性能提升
  - refactor 重构
  - revert 撤销修改
  - test 测试相关
  - docs 文档/注释
  - chore 依赖更新/脚手架配置修改等
  - workflow 工作流改进
  - ci 持续集成
  - types 类型定义文件更改
  - wip 开发中
