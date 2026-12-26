import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../console/account_pages.dart';
import '../console/review/qualification_review_page.dart';
import '../console/review/review_store.dart';
import 'api_auth_module/api_token_page/index.dart';
import 'api_auth_module/token_audit_page/index.dart';
import 'api_auth_module/token_rules_page/index.dart';
import 'finance_module/balance_adjustment_page/index.dart';
import 'finance_module/balance_page/index.dart';
import 'finance_module/balance_ledger_page/index.dart';
import 'finance_module/batch_payment_page/index.dart';
import 'finance_module/customer_card_wallet_page/index.dart';
import 'finance_module/invoice_review_page/index.dart';
import 'finance_module/invoice_records_page/index.dart';
import 'finance_module/invoice_rules_page/index.dart';
import 'finance_module/payment_rules_page/index.dart';
import 'finance_module/payout_bills_page/index.dart';
import 'finance_module/recharge_bills_page/index.dart';
import 'finance_module/receipt_confirmation_page/index.dart';
import 'finance_module/settlement_review_page/index.dart';
import 'operations_store.dart';
import 'project_module/project_list_page/index.dart';
import 'project_module/project_settings_page/index.dart';
import 'project_module/subscription_billing_page/index.dart';
import 'project_module/subscription_cancel_audit_page/index.dart';
import 'project_module/subscription_change_audit_page/index.dart';
import 'project_module/subscription_list_page/index.dart';
import 'project_module/subscription_open_audit_page/index.dart';
import 'project_module/subscription_rules_page/index.dart';
import 'qualification_module/qualification_rules_page/index.dart';
import 'qualification_module/qualification_list_page/index.dart';
import 'team_space_module/role_permissions_page/index.dart';
import 'team_space_module/team_settings_page/index.dart';
import 'team_space_module/team_space_page/index.dart';
import 'tenant_module/member_manage_page/index.dart';
import 'tenant_module/tenant_audit_page/index.dart';
import 'tenant_module/tenant_list_page/index.dart';
import 'tenant_module/tenant_settings_page/index.dart';

/// 商业运营页面共享的数据上下文。
class OperationsConsoleData {
  const OperationsConsoleData({
    required this.reviewStore,
    required this.operationsStore,
    this.invoiceInitialTab = InvoiceCenterTab.records,
    this.refundInitialApply = false,
  });

  final PlatformReviewStore reviewStore;
  final OperationsStore operationsStore;
  final InvoiceCenterTab invoiceInitialTab;
  final bool refundInitialApply;
}

/// 运营后台导航项：标题 + 真实业务页正文 Builder。
class OperationsNavItem {
  const OperationsNavItem(
    this.label,
    this.builder, {
    required this.id,
    this.groupLabel = '',
  });

  final String label;
  final String id;
  final String groupLabel;
  final Widget Function(BuildContext context, OperationsConsoleData data)
  builder;
}

/// 运营后台导航板块。
class OperationsNavSection {
  const OperationsNavSection(this.label, this.items);

  final String label;
  final List<OperationsNavItem> items;
}

/// 板块顺序与 运营后台 一致（客户管理 / 订阅与计费 / 财务管理 / 发票管理 /
/// 团队空间 / 协作管理 / 应用管理 / 资质管理 / 密钥管理）。
/// 个人中心模块已移除，不再挂在运营后台下。
/// 页面与业务端租户控制台的对应关系以 `tenantConsoleLinkages` 为唯一契约；
/// 新增或重命名菜单时需同步更新共享契约及两端契约测试。
const operationsNavSections = [
  OperationsNavSection('客户管理', [
    OperationsNavItem('客户列表', _build1, id: 'tenant-list'),
    OperationsNavItem('成员管理', _build2, id: 'members'),
    OperationsNavItem('开户审核', _build3, id: 'onboarding-audit'),
    OperationsNavItem('客户规则', _build4, id: 'tenant-settings'),
  ]),
  OperationsNavSection('订阅与计费', [
    OperationsNavItem('订阅列表', _build17, id: 'subscription-list'),
    OperationsNavItem('订阅计费', _build10, id: 'billing'),
    OperationsNavItem('订阅审核', _build11, id: 'subscription-open-audit'),
    OperationsNavItem('变更审核', _build12, id: 'subscription-change-audit'),
    OperationsNavItem('退订审核', _build13, id: 'subscription-cancel-audit'),
    OperationsNavItem('订阅规则', _build22, id: 'subscription-rules'),
  ]),
  OperationsNavSection('财务管理', [
    OperationsNavItem('客户余额', _buildBalance, id: 'balance', groupLabel: '客户资金'),
    OperationsNavItem(
      '客户余额流水',
      _buildBalanceLedger,
      id: 'balance-ledger',
      groupLabel: '客户资金',
    ),
    OperationsNavItem(
      '余额调整',
      _buildBalanceAdjustment,
      id: 'balance-adjustment',
      groupLabel: '客户资金',
    ),
    OperationsNavItem(
      '客户卡包',
      _buildCustomerCardWallet,
      id: 'customer-card-wallet',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '收款确认',
      _buildReceiptConfirmation,
      id: 'receipt-confirmation',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '收款账单',
      _build24,
      id: 'recharge-billing',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '付款审核',
      _buildSettlementReview,
      id: 'payout-review',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '批量付款',
      _buildBatchPayment,
      id: 'batch-payment',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '付款账单',
      _buildPayoutBills,
      id: 'payout-billing',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '收款策略',
      _buildCollectionRules,
      id: 'collection-rules',
      groupLabel: '外部收支',
    ),
    OperationsNavItem(
      '付款策略',
      _buildPayoutRules,
      id: 'payout-rules',
      groupLabel: '外部收支',
    ),
  ]),
  OperationsNavSection('发票管理', [
    OperationsNavItem('开票审核', _build26, id: 'invoice-review'),
    OperationsNavItem('开票记录', _build27, id: 'invoice-records'),
    OperationsNavItem('开票策略', _build29, id: 'invoice-rules'),
  ]),
  OperationsNavSection('团队空间', [
    OperationsNavItem('团队空间', _build5, id: 'team-space'),
    OperationsNavItem('角色权限', _build6, id: 'role-permissions'),
    OperationsNavItem('团队规则', _build7, id: 'team-settings'),
  ]),
  OperationsNavSection('协作管理', [
    OperationsNavItem('任务', _build18, id: 'tasks'),
    OperationsNavItem('动态', _build19, id: 'activity'),
  ]),
  OperationsNavSection('应用管理', [
    OperationsNavItem('应用列表', _build8, id: 'project-list'),
    OperationsNavItem('应用规则', _build9, id: 'project-settings'),
  ]),
  OperationsNavSection('资质管理', [
    OperationsNavItem('资质列表', _build16, id: 'qualification-list'),
    OperationsNavItem('资质审核', _build15, id: 'qualification-review'),
    OperationsNavItem('资质规则', _build23, id: 'qualification-rules'),
  ]),
  OperationsNavSection('密钥管理', [
    OperationsNavItem('令牌列表', _build14, id: 'api-tokens'),
    OperationsNavItem('令牌审核', _build20, id: 'token-audit'),
    OperationsNavItem('令牌规则', _build21, id: 'token-rules'),
  ]),
];

Widget _build1(BuildContext _, OperationsConsoleData data) =>
    TenantListBody(store: data.operationsStore);
Widget _build2(BuildContext _, OperationsConsoleData data) =>
    MemberManageBody(store: data.operationsStore);
Widget _build3(BuildContext _, OperationsConsoleData data) =>
    TenantAuditBody(store: data.operationsStore);
Widget _build4(BuildContext _, OperationsConsoleData data) =>
    TenantSettingsBody(store: data.operationsStore);
Widget _build5(BuildContext _, OperationsConsoleData data) =>
    TeamSpaceBody(store: data.operationsStore);
Widget _build6(BuildContext _, OperationsConsoleData _) =>
    const TeamRolePermissionsBody();
Widget _build7(BuildContext _, OperationsConsoleData data) =>
    TeamSettingsBody(store: data.operationsStore);
Widget _build8(BuildContext _, OperationsConsoleData data) =>
    ProjectListBody(store: data.operationsStore);
Widget _build9(BuildContext _, OperationsConsoleData data) =>
    ProjectSettingsBody(store: data.operationsStore);
Widget _build10(BuildContext _, OperationsConsoleData data) =>
    SubscriptionBillingBody(store: data.operationsStore);
Widget _build11(BuildContext _, OperationsConsoleData data) =>
    SubscriptionOpenAuditPage(store: data.reviewStore);
Widget _build12(BuildContext _, OperationsConsoleData data) =>
    SubscriptionChangeAuditBody(store: data.operationsStore);
Widget _build13(BuildContext _, OperationsConsoleData data) =>
    SubscriptionCancelAuditBody(store: data.operationsStore);
Widget _build14(BuildContext _, OperationsConsoleData data) =>
    ApiTokenBody(store: data.operationsStore);
Widget _build15(BuildContext _, OperationsConsoleData data) =>
    QualificationReviewPage(store: data.reviewStore);
Widget _build16(BuildContext _, OperationsConsoleData data) =>
    QualificationListPage(store: data.reviewStore);
Widget _build17(BuildContext _, OperationsConsoleData data) =>
    SubscriptionListBody(store: data.operationsStore);
Widget _build18(BuildContext _, OperationsConsoleData data) =>
    TenantTaskManagementView(
      store: TaskManagementStore.shared,
      tenants: [
        for (final customer in data.operationsStore.customers) customer.name,
      ],
    );
Widget _build19(BuildContext _, OperationsConsoleData _) =>
    const ActivityPage(tenantOperations: true);
Widget _build20(BuildContext _, OperationsConsoleData data) =>
    TokenAuditBody(store: data.operationsStore);
Widget _build21(BuildContext _, OperationsConsoleData data) =>
    TokenRulesBody(store: data.operationsStore);
Widget _build22(BuildContext _, OperationsConsoleData data) =>
    SubscriptionRulesBody(store: data.operationsStore);
Widget _build23(BuildContext _, OperationsConsoleData data) =>
    QualificationRulesBody(store: data.operationsStore);
Widget _build24(BuildContext _, OperationsConsoleData data) =>
    RechargeBillsBody(store: data.operationsStore);
Widget _buildReceiptConfirmation(BuildContext _, OperationsConsoleData data) =>
    ReceiptConfirmationBody(store: data.operationsStore);
Widget _buildPayoutBills(BuildContext _, OperationsConsoleData data) =>
    PayoutBillsBody(
      store: data.operationsStore,
      initialApply: data.refundInitialApply,
    );
Widget _buildSettlementReview(BuildContext _, OperationsConsoleData data) =>
    SettlementReviewBody(store: data.operationsStore);
Widget _buildBatchPayment(BuildContext _, OperationsConsoleData data) =>
    BatchPaymentBody(store: data.operationsStore);
Widget _buildBalance(BuildContext _, OperationsConsoleData data) =>
    BalanceBody(store: data.operationsStore);
Widget _buildBalanceLedger(BuildContext _, OperationsConsoleData data) =>
    CustomerBalanceLedgerBody(store: data.operationsStore);
Widget _buildBalanceAdjustment(BuildContext _, OperationsConsoleData data) =>
    BalanceAdjustmentBody(store: data.operationsStore);
Widget _buildCustomerCardWallet(BuildContext _, OperationsConsoleData data) =>
    CustomerCardWalletBody(store: data.operationsStore);
Widget _build26(BuildContext _, OperationsConsoleData data) =>
    InvoiceReviewBody(store: data.operationsStore);
Widget _build27(BuildContext _, OperationsConsoleData data) =>
    InvoiceRecordsBody(
      store: data.operationsStore,
      initialTab: data.invoiceInitialTab,
    );
Widget _buildCollectionRules(BuildContext _, OperationsConsoleData data) =>
    CollectionRulesBody(store: data.operationsStore);
Widget _buildPayoutRules(BuildContext _, OperationsConsoleData data) =>
    PayoutRulesBody(store: data.operationsStore);
Widget _build29(BuildContext _, OperationsConsoleData data) =>
    InvoiceRulesBody(store: data.operationsStore);
