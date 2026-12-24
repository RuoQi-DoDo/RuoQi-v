# operations（商业运营 / 租户管理后台）

商业运营是**平台侧租户管理入口**，默认面向全部租户；`business-pc` 是**租户侧控制台**，只面向当前登录租户。两端的菜单位置、数据边界和租户隔离规则以 `frontend/packages/common/lib/src/tenant_console_linkage.dart` 中的 `tenantConsoleLinkages` 为唯一契约。

## 与 business-pc 控制台的对应关系

| 业务端控制台 | 业务端路由 | 商业运营菜单 | 状态来源 | 说明 |
| --- | --- | --- | --- | --- |
| 工作台 | `/business/workbench` | 客户列表、订阅列表 | `BusinessConsoleStore` / `OperationsStore` | 租户查看自己的订阅；平台查看全部客户与订阅 |
| 我的订阅 | `/business/subscription` | 订阅列表、订阅审核、变更审核、退订审核、订阅规则 | 两端业务 Store + `PlatformReviewStore` | 租户提交申请/变更；平台负责审核、管理与规则配置 |
| 订阅计费 | `/business/billing` | 订阅计费 | `BusinessConsoleStore` / `OperationsStore` | 租户看自身账单；平台看全部租户账单 |
| 资质管理 | `/business/qualification` | 资质列表、资质审核、资质规则 | `QualificationStore.shared` | 资质状态、审核备注、关联客户应用必须共用同一数据源 |
| 应用市场 | `/business/market` | 订阅列表、订阅审核 | 两端业务 Store + `PlatformReviewStore` | 商城等用户授权型应用直接生效；平台只审核准入型应用 |
| 团队 | `/business/team` | 团队空间、角色权限、团队规则 | `BusinessConsoleStore` / `OperationsStore` | 租户维护自身团队；平台按租户查看和管理 |
| 任务 | `/business/tasks` | 协作 → 任务 | `TaskManagementStore.shared` | 平台查看全租户任务并可分发；业务端仅显示当前租户任务 |
| 动态 | `/business/activity` | 协作 → 动态 | `ConsoleActivityStore.shared` | 业务端按租户过滤；商业运营展示全租户动态 |
| 密钥 | `/business/keys` | API授权 → 令牌列表 / 令牌审核 / 令牌规则 | `AccessCredentialStore.shared` | 客户密钥可绑定多个应用，支持自定义或长期有效期，并同步审核与启停状态 |

仅存在于商业运营的管理入口：

- 客户：`客户列表`、`成员管理`、`开户审核`、`客户规则`
- 应用管理：`应用列表`、`应用规则`

业务端的 `多因素`、`安全`、`本土化`、`主题`、`个人档案` 属于租户/成员自助能力，不应写入商业运营业务状态，除非后续明确增加对应的平台代管接口。

## 租户视角与状态边界

- **平台商业运营**：默认查询全部租户，可筛选具体租户；任务支持分发到指定租户。
- **业务端控制台**：所有列表必须带当前租户条件，不得展示其他租户数据。
- **跨端共享原型状态**：`QualificationStore.shared`、`AccessCredentialStore.shared`、`TaskManagementStore.shared`、`ConsoleActivityStore.shared`。不要在任一端另建同名状态。
- **分端原型状态**：`OperationsStore`（平台侧）与 `BusinessConsoleStore`（租户侧）目前分别维护客户、订阅、团队等原型数据。接入真实 API 后，两端必须使用同一个 `tenantId` 和服务端租户域作为事实来源。
- **动态归属**：调用 `ConsoleActivityStore.record` 写入租户业务事件时必须传 `tenantName`；平台/内部事件可留空。
- **应用访问模式**：`TenantApplicationAccessType` 区分用户授权与平台审核；只有平台审核型应用会进入订阅审核列表。

修改任一端菜单时，需要同步更新 `tenantConsoleLinkages` 或 `platformOnlyOperationsNavIds`，并运行以下防漂移测试：

- `business-pc/test/tenant_console_linkage_test.dart`
- `platform-pc/test/tenant_console_linkage_test.dart`

按左侧菜单一个板块一个目录，目录名与板块名一一对应，方便定位每个板块下的页面：

| 目录 | 内容 |
| --- | --- |
| `tenant_module/` | 客户列表、成员管理、开户审核、客户规则 |
| `team_space_module/` | 客户团队、角色权限、团队规则 |
| （复用 `common`） | 协作：任务、动态 |
| `project_module/` | 客户应用、应用规则、订阅列表、订阅计费、订阅/变更/退订审核、订阅规则 |
| `qualification_module/` | 企业资质列表、资质审核、资质规则 |
| `api_auth_module/` | 令牌列表、令牌审核、令牌规则 |

- `operations_console_dialog.dart`：运营后台入口弹窗（根目录）。
- `operations_sidebar.dart`：左侧树形菜单（板块 → 页面）。
- `operations_action_dialog.dart`：内容区内嵌动作面板工具，供各板块页面复用。
- `operations_store.dart`：平台侧商业运营原型状态，供客户、成员、团队、应用、订阅、审核与令牌页面共享。
- `operations_rules.dart`：客户规则、团队规则、应用规则、资质规则和订阅规则的统一模型；每类规则都支持多应用适用范围。
- `shared/operations_rule_widgets.dart`：规则页复用的多应用范围选择、开关和保存/还原操作。
- 各业务页均为可直接操作的原型：支持搜索、状态筛选、详情/设置面板及审核状态联动。

个人中心模块已移除；平台端仅保留工作台、系统管理、商业运营和 WMS 控制台。
