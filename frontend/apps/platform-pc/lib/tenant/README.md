# operations（商业运营 / 租户管理后台）

商业运营是**平台侧租户管理入口**，默认面向全部租户；`business-pc` 是**租户侧控制台**，只面向当前登录租户。两端的菜单位置、数据边界和租户隔离规则以 `frontend/packages/common/lib/src/tenant_console_linkage.dart` 中的 `tenantConsoleLinkages` 为唯一契约。
在应用目录中，商业运营与 `business-pc` 登录后的租户工作台共同归属“租户域（tenant）”。
应用市场的商品、上架状态和市场规则属于“系统管理 → 应用域”，商业运营只保留订阅、审核与计费流程。

## 与 business-pc 控制台的对应关系

| 业务端控制台 | 业务端路由 | 商业运营菜单 | 状态来源 | 说明 |
| --- | --- | --- | --- | --- |
| 工作台 | `/business/workbench` | 客户列表、订阅列表 | `BusinessConsoleStore` / `OperationsStore` | 租户查看自己的订阅；平台查看全部客户与订阅 |
| 我的订阅 | `/business/subscription` | 订阅列表、订阅审核、变更审核、退订审核、订阅规则 | 两端业务 Store + `PlatformReviewStore` | 租户提交申请/变更；平台负责审核、管理与规则配置 |
| 订阅计费 | `/business/billing` | 订阅计费 | `BusinessConsoleStore` / `OperationsStore` | 租户看自身账单；平台看全部租户账单 |
| 支付申请 | `/business/recharge` | 收款策略、收款账单 | `BillingInvoiceStore.shared` | 租户查看待支付申请；充值入口位于我的余额，在线付款或对公汇款结果同步到平台收款账单 |
| 支付账单 | `/business/recharge-billing` | 收款账单 | `BillingInvoiceStore.shared` | 租户视角为向平台支付的充值/赠送/订阅支付账单；平台视角为向租户收取的回款账单 |
| 收款账单 | `/business/receipt-billing` | 付款账单 | `BillingInvoiceStore.shared` | 两端均以“类型”区分平台结算与退款，且只展示已成功的结算付款和已完成退款 |
| 收款申请 | `/business/receipt-apply` | 付款审核、批量付款、付款账单 | `BillingInvoiceStore.shared` | 租户按平台付款类型策略提交收款申请；平台在付款审核通过后进入批量付款，付款成功后进入租户收款账单 |
| 我的余额 | `/business/my-balance` | 客户余额 | `BillingInvoiceStore.shared` | 租户查看自身余额构成；平台按客户跨租户查看同一余额数据 |
| 余额流水 | `/business/balance-ledger` | 客户余额流水 | `BillingInvoiceStore.shared` | 租户逐笔查看自身余额增减、冻结与解冻；平台跨租户查询并按客户、方向、业务类型和关联单号筛选 |
| 卡包管理 | `/business/card-wallet` | 客户卡包 | `CardWalletStore.shared` | 租户管理自身移动钱包与银行卡；平台按客户跨租户管理默认、启停和移除 |
| 开票记录 | `/business/invoice-records` | 开票记录 | `BillingInvoiceStore.shared` | 租户查看自身记录；平台跨租户查看、下载与作废；页内“申请开票”按钮进入申请子视图 |
| 资质管理 | `/business/qualification` | 资质列表、资质审核、资质规则 | `QualificationStore.shared` | 资质状态、审核备注、关联客户应用必须共用同一数据源 |
| 应用市场 | `/business/market` | 订阅列表、订阅审核 | 两端业务 Store + `PlatformReviewStore` | 商城等用户授权型应用直接生效；平台只审核准入型应用 |
| 团队 | `/business/team` | 团队空间、角色权限、团队规则 | `BusinessConsoleStore` / `OperationsStore` | 租户维护自身团队；平台按租户查看和管理 |
| 任务 | `/business/tasks` | 协作管理 → 任务 | `TaskManagementStore.shared` | 平台查看全租户任务并可分发；业务端仅显示当前租户任务 |
| 动态 | `/business/activity` | 协作管理 → 动态 | `ConsoleActivityStore.shared` | 业务端按租户过滤；商业运营展示全租户动态 |
| 密钥 | `/business/keys` | 密钥管理 → 令牌列表 / 令牌审核 / 令牌规则 | `AccessCredentialStore.shared` | 客户密钥可绑定多个应用，支持自定义或长期有效期，并同步审核与启停状态 |

仅存在于商业运营的管理入口：

- 客户管理：`客户列表`、`成员管理`、`开户审核`、`客户规则`
- 客户应用：`应用列表`、`应用规则`
- 财务管理：`客户资金`（客户余额、客户余额流水、余额调整）；`外部收支`（客户卡包、收款确认、收款账单、付款审核、批量付款、付款账单、收款策略、付款策略）。其中收款策略含全局与收款类型策略，付款策略含全局策略、付款类型策略与退款策略。
- 发票管理：`开票审核`、`开票记录`、`开票策略`

业务端的 `多因素`、`安全`、`本土化`、`主题`、`个人档案` 属于租户/成员自助能力，不应写入商业运营业务状态，除非后续明确增加对应的平台代管接口。

## 租户视角与状态边界

- **平台商业运营**：默认查询全部租户，可筛选具体租户；任务支持分发到指定租户。
- **业务端控制台**：所有列表必须带当前租户条件，不得展示其他租户数据。
- **跨端共享原型状态**：`QualificationStore.shared`、`AccessCredentialStore.shared`、`TaskManagementStore.shared`、`ConsoleActivityStore.shared`、`BillingInvoiceStore.shared`。不要在任一端另建同名状态。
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
| （复用 `common`） | 协作管理：任务、动态 |
| `project_module/` | 客户应用、应用规则、订阅列表、订阅计费、订阅/变更/退订审核、订阅规则 |
| `finance_module/` | 客户余额、客户余额流水、余额调整、客户卡包、收款账单、收款确认、付款审核（含结算付款与退款）、批量付款（审核通过的结算记录按付款方式批量付款）、付款账单（仅展示成功的结算付款与已完成退款，保留旧退款申请地址兼容）、开票审核、开票记录（含申请开票子视图）、收款策略（含全局与按收款类型覆盖）、付款策略（含全局策略、按付款类型覆盖与退款策略）、开票策略 |
| `qualification_module/` | 企业资质列表、资质审核、资质规则 |
| `api_auth_module/` | 令牌列表、令牌审核、令牌规则 |

- `operations_console_dialog.dart`：运营后台入口弹窗（根目录）。
- `operations_sidebar.dart`：左侧树形菜单（板块 → 菜单分组 → 页面）；财务管理按“客户资金 / 外部收支”分组。
- `operations_action_dialog.dart`：内容区内嵌动作面板工具，供各板块页面复用。
- `operations_store.dart`：平台侧商业运营原型状态，供客户、成员、团队、应用、订阅、审核与令牌页面共享。
- 财务、发票页面共用 `common` 中的 `BillingInvoiceStore` 与账单 / 退款 / 开票组件；平台侧按客户筛选，默认跨租户展示。
- 余额流水与余额使用同一份数据源：充值、赠送、消费、开票占用、余额支付、退款冻结与到账都会生成收入、支出、冻结或解冻记录，并保存变动前后余额、所属应用、关联单号和渠道。
- 订阅应用产生的消耗与余额支付扣减会关联到具体订阅应用；租户“我的余额”中未归属应用的充值等租户级费用显示为“控制台（不属于任何应用）”。
- 余额调整仅由商业运营在特殊对账、补偿或更正场景发起；提交时必须选择客户、调整方向、金额、所属应用，并填写调整原因和审批单号，调减金额不能超过当前可用余额。每次调整生成独立余额调整单并同步写入客户余额流水，租户端余额与流水实时联动。
- 退款申请提交后先进入“待处理”，在“付款审核”中与其他出款业务统一处理；通过后进入“处理中”，再完成退款，驳回需填写原因并释放可退额度。
- 对公转账在“收款确认”核对银行流水后计入租户余额；结算收款在“付款审核”通过后进入“待付款”，在“批量付款”成功后才进入付款账单和租户收款账单。
- 开票申请提交后先进入“待审核”，由“开票审核”通过后进入“开票中”，再完成开具；驳回需填写原因，租户端开票记录页会同步展示。
- 收款策略（含全局与按收款类型覆盖）、付款策略（含全局策略、按付款类型覆盖与退款策略）及“开票策略”均保存到 `BillingInvoiceStore.shared`，分别约束各收款类型的启用状态与单笔限额、不同付款类型的结算周期 / 最低付款 / 自动付款及退款审核与时效，以及开票申请规则。
- `operations_rules.dart`：客户规则、团队规则、应用规则、资质规则和订阅规则的统一模型；每类规则都支持多应用适用范围。
- `shared/operations_rule_widgets.dart`：规则页复用的多应用范围选择、开关和保存/还原操作。
- 各业务页均为可直接操作的原型：支持搜索、状态筛选、详情/设置面板及审核状态联动。

个人中心模块已移除；平台端仅保留工作台、系统管理、商业运营和 WMS 控制台。
