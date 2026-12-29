/// 业务端租户控制台与平台端商业运营之间的页面/状态映射。
///
/// `business-pc` 是租户侧工作台，展示当前租户的数据；
/// `platform-pc` 的商业运营是平台侧管理端，默认查看全部租户，
/// 再通过所属租户筛选或任务分发定位到具体租户。
///
/// 新增、改名或删除任一侧菜单时，必须同步更新此清单及对应测试，
/// 避免两端出现同名不同语义或各自维护一套状态的问题。
class TenantConsoleLinkage {
  const TenantConsoleLinkage({
    required this.businessSection,
    required this.businessLabel,
    required this.businessRoute,
    required this.platformNavIds,
    required this.platformLabels,
    required this.stateSource,
    required this.note,
  });

  /// `BusinessConsoleSection` 的枚举名。
  final String businessSection;

  /// 业务端菜单文案。
  final String businessLabel;

  /// 业务端路由地址。
  final String businessRoute;

  /// 对应的商业运营 `OperationsNavItem.id` 集合；为空表示租户自助页面。
  final List<String> platformNavIds;

  /// 对应的商业运营菜单文案，顺序与 [platformNavIds] 一致。
  final List<String> platformLabels;

  /// 两端共享的数据源或接口边界。
  final String stateSource;

  /// 页面职责和联动规则备注。
  final String note;

  bool get hasOperationsCounterpart => platformNavIds.isNotEmpty;
}

/// 业务端控制台全部菜单到商业运营的规范映射。
const tenantConsoleLinkages = <TenantConsoleLinkage>[
  TenantConsoleLinkage(
    businessSection: 'participation',
    businessLabel: '工作台',
    businessRoute: '/business/workbench',
    platformNavIds: ['tenant-list', 'subscription-list'],
    platformLabels: ['客户列表', '订阅列表'],
    stateSource: 'BusinessConsoleStore / OperationsStore',
    note: '租户查看已开通和审核中的订阅；平台按客户聚合查看租户与订阅。',
  ),
  TenantConsoleLinkage(
    businessSection: 'subscription',
    businessLabel: '我的订阅',
    businessRoute: '/business/subscription',
    platformNavIds: [
      'subscription-list',
      'subscription-open-audit',
      'subscription-change-audit',
      'subscription-cancel-audit',
      'subscription-rules',
    ],
    platformLabels: ['订阅列表', '订阅审核', '变更审核', '退订审核', '订阅规则'],
    stateSource: 'BusinessConsoleStore / OperationsStore + PlatformReviewStore',
    note: '租户查看和提交订阅变更；平台查看全量订阅并处理准入、变更与退订审核。',
  ),
  TenantConsoleLinkage(
    businessSection: 'billing',
    businessLabel: '订阅计费',
    businessRoute: '/business/billing',
    platformNavIds: ['billing'],
    platformLabels: ['订阅计费'],
    stateSource: 'BusinessConsoleStore / OperationsStore',
    note: '租户查看自身账单；平台查看所有租户的订阅计费记录。',
  ),
  TenantConsoleLinkage(
    businessSection: 'myBalance',
    businessLabel: '我的余额',
    businessRoute: '/business/my-balance',
    platformNavIds: ['balance'],
    platformLabels: ['客户余额'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '租户查看当前账户余额及充值、赠送、消耗、开票占用和可退款金额，并通过页内充值子视图完成在线充值或对公汇款；平台跨租户查看同一余额构成。',
  ),
  TenantConsoleLinkage(
    businessSection: 'balanceLedger',
    businessLabel: '余额流水',
    businessRoute: '/business/balance-ledger',
    platformNavIds: ['balance-ledger'],
    platformLabels: ['客户余额流水'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '租户逐笔查看当前租户余额的收入、支出、冻结与解冻；平台以客户余额流水视角跨租户对账，并可按客户、方向、业务类型及关联单号筛选。',
  ),
  TenantConsoleLinkage(
    businessSection: 'recharge',
    businessLabel: '支付申请',
    businessRoute: '/business/recharge',
    platformNavIds: ['collection-rules', 'recharge-billing'],
    platformLabels: ['收款策略', '收款账单'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '租户查看待付款、待审核和已取消的支付申请；充值入口位于我的余额，成功付款进入支付账单并同步到平台收款账单。',
  ),
  TenantConsoleLinkage(
    businessSection: 'rechargeBilling',
    businessLabel: '支付账单',
    businessRoute: '/business/recharge-billing',
    platformNavIds: ['recharge-billing'],
    platformLabels: ['收款账单'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '租户查看向平台支付的充值/赠送支付账单；平台以收款账单视角查看全部租户的回款。',
  ),
  TenantConsoleLinkage(
    businessSection: 'receiptApply',
    businessLabel: '收款申请',
    businessRoute: '/business/receipt-apply',
    platformNavIds: ['payout-review', 'batch-payment', 'payout-billing'],
    platformLabels: ['付款审核', '批量付款', '付款账单'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '租户按平台付款策略提交收款申请；平台付款审核通过后进入批量付款，付款成功后记录进入租户收款账单。',
  ),
  TenantConsoleLinkage(
    businessSection: 'receiptBilling',
    businessLabel: '收款账单',
    businessRoute: '/business/receipt-billing',
    platformNavIds: ['payout-billing'],
    platformLabels: ['付款账单'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '两端收款/付款账单业务均只展示已成功的结算和已完成退款；平台通过付款审核处理待处理记录。',
  ),
  TenantConsoleLinkage(
    businessSection: 'cardWallet',
    businessLabel: '卡包管理',
    businessRoute: '/business/card-wallet',
    platformNavIds: ['customer-card-wallet'],
    platformLabels: ['客户卡包'],
    stateSource: 'CardWalletStore',
    note: '租户管理自身移动钱包与银行卡；平台以客户卡包视角按租户查看并管理默认、启停和移除。',
  ),
  TenantConsoleLinkage(
    businessSection: 'invoiceRecords',
    businessLabel: '开票记录',
    businessRoute: '/business/invoice-records',
    platformNavIds: ['invoice-records'],
    platformLabels: ['开票记录'],
    stateSource: 'BillingInvoiceStore.shared',
    note: '开票记录页内含申请开票子视图；租户查看自身记录并提交申请，平台跨租户查看、申请、下载与作废。',
  ),
  TenantConsoleLinkage(
    businessSection: 'qualification',
    businessLabel: '资质管理',
    businessRoute: '/business/qualification',
    platformNavIds: [
      'qualification-list',
      'qualification-review',
      'qualification-rules',
    ],
    platformLabels: ['资质列表', '资质审核', '资质规则'],
    stateSource: 'QualificationStore.shared',
    note: '资质状态、审核备注和关联客户应用必须在同一数据源内联动。',
  ),
  TenantConsoleLinkage(
    businessSection: 'market',
    businessLabel: '应用市场',
    businessRoute: '/business/market',
    platformNavIds: [
      'subscription-list',
      'subscription-open-audit',
      'subscription-rules',
    ],
    platformLabels: ['订阅列表', '订阅审核', '订阅规则'],
    stateSource: 'TenantApplicationMarketStore.shared / BusinessConsoleStore / OperationsStore + PlatformReviewStore',
    note: '市场商品、上下架和访问模式在系统管理-应用域维护；商业运营负责订阅、审核和计费。用户授权型直接生效，平台审核型进入订阅审核。',
  ),
  TenantConsoleLinkage(
    businessSection: 'team',
    businessLabel: '团队',
    businessRoute: '/business/team',
    platformNavIds: ['team-space', 'role-permissions', 'team-settings'],
    platformLabels: ['团队空间', '角色权限', '团队规则'],
    stateSource: 'BusinessConsoleStore / OperationsStore',
    note: '租户维护自己的团队；平台按租户查看团队空间、角色权限和策略。',
  ),
  TenantConsoleLinkage(
    businessSection: 'tasks',
    businessLabel: '任务',
    businessRoute: '/business/tasks',
    platformNavIds: ['tasks'],
    platformLabels: ['任务'],
    stateSource: 'TaskManagementStore.shared',
    note: '平台查看全租户任务并可分发；业务端只展示当前租户的任务。',
  ),
  TenantConsoleLinkage(
    businessSection: 'activity',
    businessLabel: '动态',
    businessRoute: '/business/activity',
    platformNavIds: ['activity'],
    platformLabels: ['动态'],
    stateSource: 'ConsoleActivityStore.shared',
    note: '业务端只看当前租户动态；商业运营看全租户动态并显示所属租户。',
  ),
  TenantConsoleLinkage(
    businessSection: 'keys',
    businessLabel: '密钥',
    businessRoute: '/business/keys',
    platformNavIds: ['api-tokens', 'token-audit', 'token-rules'],
    platformLabels: ['令牌列表', '令牌审核', '令牌规则'],
    stateSource: 'AccessCredentialStore.shared',
    note: '客户密钥按所属应用、审核状态和启停状态同步到商业运营令牌列表、审核与规则。',
  ),
  TenantConsoleLinkage(
    businessSection: 'mfa',
    businessLabel: '多因素',
    businessRoute: '/business/mfa',
    platformNavIds: [],
    platformLabels: [],
    stateSource: '租户账号安全域',
    note: '租户自助安全能力，当前商业运营不提供代管入口。',
  ),
  TenantConsoleLinkage(
    businessSection: 'security',
    businessLabel: '安全',
    businessRoute: '/business/security',
    platformNavIds: [],
    platformLabels: [],
    stateSource: '租户账号安全域',
    note: '租户自助安全能力，商业运营仅通过客户列表和客户规则管理账号状态。',
  ),
  TenantConsoleLinkage(
    businessSection: 'localization',
    businessLabel: '本土化',
    businessRoute: '/business/localization',
    platformNavIds: [],
    platformLabels: [],
    stateSource: '租户本地外观配置',
    note: '仅影响当前租户界面，不应写入商业运营业务状态。',
  ),
  TenantConsoleLinkage(
    businessSection: 'theme',
    businessLabel: '主题',
    businessRoute: '/business/theme',
    platformNavIds: [],
    platformLabels: [],
    stateSource: '租户本地外观配置',
    note: '仅影响当前租户界面，不应写入商业运营业务状态。',
  ),
  TenantConsoleLinkage(
    businessSection: 'profile',
    businessLabel: '个人档案',
    businessRoute: '/business/profile',
    platformNavIds: [],
    platformLabels: [],
    stateSource: '租户当前登录账号',
    note: '只维护当前成员资料，不属于商业运营的租户级管理数据。',
  ),
];

/// 仅存在于商业运营、没有直接业务端同名页面的管理入口。
const platformOnlyOperationsNavIds = <String>{
  'members',
  'onboarding-audit',
  'tenant-settings',
  'project-list',
  'project-settings',
  'receipt-confirmation',
  'payout-review',
  'balance-adjustment',
  'invoice-review',
  'collection-rules',
  'payout-rules',
  'invoice-rules',
};

TenantConsoleLinkage? tenantConsoleLinkageForBusinessSection(String section) {
  for (final linkage in tenantConsoleLinkages) {
    if (linkage.businessSection == section) return linkage;
  }
  return null;
}

List<TenantConsoleLinkage> tenantConsoleLinkagesForPlatformNav(String navId) {
  return tenantConsoleLinkages
      .where((linkage) => linkage.platformNavIds.contains(navId))
      .toList(growable: false);
}
