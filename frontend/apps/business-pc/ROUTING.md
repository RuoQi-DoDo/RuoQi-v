# 业务端路由

业务端使用 `go_router`。根地址 `/` 会重定向到 `/business/workbench`。

## 页面路由

| 页面 | 路由 |
| --- | --- |
| 工作台 | `/business/workbench` |
| 我的订阅 | `/business/subscription` |
| 任务 | `/business/tasks` |
| 动态 | `/business/activity` |
| 团队 | `/business/team` |
| 订阅计费 | `/business/billing` |
| 支付申请 | `/business/recharge` |
| 支付账单 | `/business/recharge-billing` |
| 收款账单 | `/business/receipt-billing` |
| 收款申请 | `/business/receipt-apply` |
| 我的余额 | `/business/my-balance` |
| 余额流水 | `/business/balance-ledger` |
| 卡包管理 | `/business/card-wallet` |
| 开票记录 | `/business/invoice-records` |
| 本土化 | `/business/localization` |
| 密钥 | `/business/keys` |
| 多因素 | `/business/mfa` |
| 安全 | `/business/security` |
| 资质管理 | `/business/qualification` |
| 主题 | `/business/theme` |
| 个人档案 | `/business/profile` |
| 应用市场 | `/business/market` |

## 控制台路由

| 页面 | 路由 |
| --- | --- |
| 业务应用 | `/business/apps/:appId` |
| 团队管理 | `/business/team-manage/:tabRouteId/:teamId` |

团队管理的 `tabRouteId` 定义在 `team_management_page.dart`，应用 ID 来自
`businessConsoleApps`。控制台页面是独立顶层路由，刷新和深链接时不会依赖
之前的弹窗栈。

页面路径使用可读的英文语义段。只有指向具体业务实体时，末段才使用实体 ID，
例如 `/business/team-manage/projects/amie-mall`。

Flutter Web 若使用默认哈希 URL 策略，地址栏中的实际形式可能是
`/#/business/tasks`，路由语义与上表一致。

工作台展示已成功订阅并开通的应用与项目；应用市场用于申请订阅；“我的订阅”
管理订阅申请、续费、套餐变更与退订，“订阅计费”独立展示订阅账单；
“支付申请”“支付账单”“收款账单”“收款申请”“我的余额”“开票记录”共同承载付款、收款、退款、余额与发票能力；
业务端直接以“我的钱包”（我的余额、余额流水）与“外部收支”（支付申请、支付账单、收款申请、收款账单、卡包管理）作为一级菜单分组；
“支付申请”和“收款申请”默认展示申请记录；“收款申请”通过页头“发起申请”进入申请子视图，“支付申请”仅展示待付款、待审核和已取消记录，首列为“申请编号”，类型显示充值、订阅、保证金等短文案，并支持勾选待付款记录后选择付款方式批量付款；余额支付需完成手机验证码验证并扣减可用余额；
“我的余额”通过页头“充值”按钮进入充值子视图，在线充值或对公汇款成功后余额实时更新，成功付款在“支付账单”中查看；
“余额流水”按交易时间、方向、业务类型、应用、关联单号、渠道、变动金额和变动前后余额展示充值、赠送、消费、开票占用、余额支付及退款冻结/解冻，并支持搜索与筛选；
“支付账单”只展示状态为“成功”的支付记录；
“卡包管理”用于管理支付宝、微信、MOMO 等移动钱包及借记卡、信用卡，支持添加、分类筛选、设为默认、启停和移除；
“收款申请”只展示处理中和已取消记录，支持查看申请详情，成功收款在“收款账单”中查看；
“收款申请”支持勾选处理中记录并批量撤销，撤销后记录保留为“已取消”；
财务申请与账单列表统一展示“应用”字段，当前充值、订阅、保证金等默认归入“租户空间”；
“收款账单”只展示已成功的结算收款和已完成退款，退款到账后作为其中一种业务类型展示；
“我的余额”展示当前租户可用余额及充值、赠送、保证金、销售结算、推广收益、余额调整、开票占用和可退款金额；余额构成按所属应用及编号展示，保证金、销售结算及余额支付扣减中的订阅费用对应到具体订阅应用，充值等租户级费用显示为“控制台（不属于任何应用）”；平台余额调整会实时同步到我的余额与余额流水；
“收款申请”按平台付款策略提交，子视图可选择控制台（不属于任何应用）或已订阅应用，展示对应可收款金额与已完成结算订单依据，提现金额不得超过可收款金额并在申请中关联订单数据，支付方式在平台启用的银行转账、微信、支付宝中选择；平台付款审核通过后进入批量付款，付款成功后才进入收款账单。“申请退款”入口已移除。旧地址
`/business/refund-billing`、`/business/refund-apply`、`/business/refund-management`
及 `/business/receipt-billing?apply=1` 均兼容跳转到“收款账单”。
“申请开票”位于“开票记录”页的子视图中，可通过页头“申请开票”按钮进入；旧地址
`/business/invoice-apply` 会兼容跳转到该子视图。
