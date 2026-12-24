# IAM 服务

身份与访问管理服务（HTTP + RPC），统一平台账号体系。

## 设计动机

IAM 服务统一账号与登录流程，通过 JWT 中已签名的 `realm` 区分平台运营账号和外部账号。

## 账户模型

- **平台运营账号**（realm=platform）：仅用于平台管理面，当前存储在 `iam_user.realm = 'platform'`
- **外部账号**（realm=external）：用户在各终端注册时创建，通过租户和团队访问应用

两套账号共享相同的认证流程（登录、JWT 签发、Token 刷新），realm 来自 JWT payload，不可伪造。
账号域创建后不可修改；公共自注册固定创建 `external` 账号，平台用户管理只维护 `sys` 账号。

## 安全约束

- realm 来自已签名 JWT，不可由请求参数覆盖
- 平台管理路由要求 `realm=platform`，租户和租户团队自服务要求 `realm=external`
- 认证后的平台、商业和共享路由启用 realm datascope，查询 `IamUser` 自动按账号域过滤
- 部署时中台实例监听内网端口，外部实例监听公网端口，路由注册按实例区分

## 平台 RBAC

- `iam_platform_role`：平台运营角色
- `iam_platform_user_role`：平台账号角色关联
- `iam_platform_role_api`：平台角色 API 权限
- `iam_platform_role_menu`：平台角色菜单权限

平台角色与 Tenant Team 的 `tm_role` 完全分离。

## 子模块

| 目录 | 协议 | 用途 |
|------|------|------|
| `iam_api` | HTTP | 前端调用：登录、注册、用户管理、角色、Token |
| `iam_rpc` | RPC | 服务间调用：GetUser、CheckPermission、GetUserRoles |
