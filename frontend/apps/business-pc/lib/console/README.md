# business-pc console（租户控制台）

`business-pc` 的 `console/` 是**当前租户侧**的业务控制台，不是平台管理后台。平台侧对应入口位于 `platform-pc/lib/tenant/` 的商业运营控制台。

## 菜单与商业运营映射

菜单、路由和状态边界的唯一契约是 `common` 中的 `tenantConsoleLinkages`：

- 业务端 `业务` 分组（我的订阅、订阅计费、资质管理）对应商业运营的订阅与计费、资质管理。
- 业务端 `协作` 分组（团队、任务、动态）对应商业运营的团队空间、协作 → 任务/动态。
- 业务端 `账号 → 密钥` 对应商业运营的 API授权 → 令牌列表 / 令牌审核 / 令牌规则；每个租户密钥可同时绑定多个业务端应用。
- 应用市场按访问策略分为两类：商城等 `用户授权` 型应用确认授权后直接生效；WMS/ERP 等 `平台审核` 型应用才进入商业运营订阅审核。
- 应用访问模式以 `common` 中的 `tenantApplicationAccessPolicies` 为唯一契约，不要在页面里自行判断应用名称。
- `多因素`、`安全`、`本土化`、`主题`、`个人档案` 是租户或成员自助能力，当前没有商业运营代管页面。
- 商业运营的客户规则、团队规则、应用规则、资质规则、订阅规则均按多个客户应用配置适用范围。

## 数据与租户隔离

- `QualificationStore.shared`：业务资质与平台资质审核共用。
- `AccessCredentialStore.shared`：客户密钥与平台 API Token 共用，包含多应用归属、自定义/长期有效期、审核状态、启停状态和统一令牌规则。
- `TaskManagementStore.shared`：业务任务与商业运营租户任务共用；业务端必须传当前 `tenantName`。
- `ConsoleActivityStore.shared`：业务动态与商业运营全租户动态共用；读取时按当前租户过滤。
- 写入租户级动态时必须带 `tenantName`，避免业务端看到其他租户事件。
- 新增租户业务数据时，模型必须包含租户标识；界面层不得通过“列表恰好只有当前租户数据”来隐式隔离。
- `OperationsStore` 与 `BusinessConsoleStore` 当前分别承载平台侧和租户侧的原型状态；接入 API 后必须以服务端租户域和数据归属为准，不再各自扩展一套不兼容模型。

## 修改检查

新增或重命名控制台菜单时：

1. 更新 `tenantConsoleLinkages` 或 `platformOnlyOperationsNavIds`。
2. 同步更新对应页面路由与平台商业运营菜单。
3. 运行 `tenant_console_linkage_test.dart`，确保两端映射没有缺失或文案漂移。
