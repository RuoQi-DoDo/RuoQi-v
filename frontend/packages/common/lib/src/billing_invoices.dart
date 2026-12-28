import 'package:material_ui/material_ui.dart';

import 'activity_feed.dart';
import 'balance_ledger.dart';
import 'tenant_context.dart';

/// 账单类型：充值、赠送、订阅与保证金。
enum RechargeBillKind {
  recharge('充值账单', '充值'),
  gift('赠送账单', '赠送'),
  subscription('订阅账单', '订阅'),
  deposit('保证金账单', '保证金');

  const RechargeBillKind(this.label, this.shortLabel);

  final String label;
  final String shortLabel;
}

/// 账单状态。
abstract final class RechargeBillStatus {
  static const pending = '待审核';
  static const payable = '待付款';
  static const success = '成功';
  static const cancelled = '已取消';
  static const refunded = '已退款';
}

/// 平台付款/租户收款结算账单状态。
abstract final class SettlementBillStatus {
  static const processing = '处理中';
  static const approved = '待付款';
  static const success = '成功';
  static const cancelled = '已取消';
}

/// 退款申请状态。
abstract final class RefundRequestStatus {
  static const pending = '待审核';
  static const processing = '处理中';
  static const completed = '已退款';
  static const rejected = '已驳回';
}

/// 账户充值、赠送或订阅账单。
class RechargeBill {
  const RechargeBill({
    required this.id,
    required this.tenantName,
    required this.kind,
    required this.amount,
    required this.status,
    required this.method,
    required this.createdAt,
    this.reviewNote = '',
    this.reviewedAt = '',
    this.payerName = '',
    this.bankSerial = '',
    this.remittanceTime = '',
    this.remark = '',
    this.applicationName = '租户空间',
  });

  final String id;
  final String tenantName;
  final RechargeBillKind kind;
  final int amount;
  final String status;
  final String method;
  final String createdAt;
  final String reviewNote;
  final String reviewedAt;
  final String payerName;
  final String bankSerial;
  final String remittanceTime;
  final String remark;
  final String applicationName;

  bool get isSuccess => status == RechargeBillStatus.success;

  bool get isPending => status == RechargeBillStatus.pending;

  bool get canRefund =>
      kind == RechargeBillKind.recharge && status == RechargeBillStatus.success;

  RechargeBill copyWith({
    String? status,
    String? reviewNote,
    String? reviewedAt,
    String? method,
  }) {
    return RechargeBill(
      id: id,
      tenantName: tenantName,
      kind: kind,
      amount: amount,
      status: status ?? this.status,
      method: method ?? this.method,
      createdAt: createdAt,
      reviewNote: reviewNote ?? this.reviewNote,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      payerName: payerName,
      bankSerial: bankSerial,
      remittanceTime: remittanceTime,
      remark: remark,
      applicationName: applicationName,
    );
  }
}

/// 平台向租户付款、租户从平台收款的结算账单。
class SettlementBill {
  const SettlementBill({
    required this.id,
    required this.tenantName,
    required this.amount,
    required this.status,
    required this.method,
    required this.cycle,
    required this.createdAt,
    this.reviewNote = '',
    this.reviewedAt = '',
    this.remark = '',
    this.applicationName = '租户空间',
    this.applicationId = '',
    this.settlementOrderIds = const [],
  });

  final String id;
  final String tenantName;
  final int amount;
  final String status;
  final String method;
  final String cycle;
  final String createdAt;
  final String reviewNote;
  final String reviewedAt;
  final String remark;
  final String applicationName;
  final String applicationId;
  final List<String> settlementOrderIds;

  bool get isSuccess => status == SettlementBillStatus.success;

  bool get isProcessing => status == SettlementBillStatus.processing;

  bool get isApproved => status == SettlementBillStatus.approved;

  SettlementBill copyWith({
    String? status,
    String? method,
    String? reviewNote,
    String? reviewedAt,
    String? remark,
    String? applicationName,
  }) {
    return SettlementBill(
      id: id,
      tenantName: tenantName,
      amount: amount,
      status: status ?? this.status,
      method: method ?? this.method,
      cycle: cycle,
      createdAt: createdAt,
      reviewNote: reviewNote ?? this.reviewNote,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      remark: remark ?? this.remark,
      applicationName: applicationName ?? this.applicationName,
      applicationId: applicationId,
      settlementOrderIds: settlementOrderIds,
    );
  }
}

/// 订阅应用可收款的已完成结算订单依据。
class SettlementOrderRecord {
  const SettlementOrderRecord({
    required this.id,
    required this.tenantName,
    required this.applicationId,
    required this.applicationName,
    required this.amount,
    required this.settledAt,
    this.status = '已完成结算',
    this.remark = '',
  });

  final String id;
  final String tenantName;
  final String applicationId;
  final String applicationName;
  final int amount;
  final String settledAt;
  final String status;
  final String remark;
}

/// 一条账号级退款申请。
class RefundRequest {
  const RefundRequest({
    required this.id,
    required this.tenantName,
    required this.appliedAt,
    required this.amount,
    required this.status,
    this.actualAmount = 0,
    this.reason = '',
    this.reviewNote = '',
    this.reviewedAt = '',
    this.applicationName = '租户空间',
  });

  final String id;
  final String tenantName;
  final String appliedAt;

  /// 提交申请时应退金额。
  final int amount;

  /// 实际到账金额；处理中时通常为 0。
  final int actualAmount;
  final String reason;
  final String status;
  final String reviewNote;
  final String reviewedAt;
  final String applicationName;

  bool get isPending => status == RefundRequestStatus.pending;

  bool get isProcessing => status == RefundRequestStatus.processing;

  bool get isRejected => status == RefundRequestStatus.rejected;

  bool get canApprove => isPending;

  bool get canComplete => isProcessing;

  bool get canReject => isPending;

  RefundRequest copyWith({
    int? actualAmount,
    String? status,
    String? reason,
    String? reviewNote,
    String? reviewedAt,
    String? applicationName,
  }) {
    return RefundRequest(
      id: id,
      tenantName: tenantName,
      appliedAt: appliedAt,
      amount: amount,
      actualAmount: actualAmount ?? this.actualAmount,
      reason: reason ?? this.reason,
      status: status ?? this.status,
      reviewNote: reviewNote ?? this.reviewNote,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      applicationName: applicationName ?? this.applicationName,
    );
  }
}

/// 开票口径：按充值金额或按消耗金额。
enum InvoiceApplicationMode {
  recharge('按充值金额开票'),
  consumption('按消耗金额开票');

  const InvoiceApplicationMode(this.label);

  final String label;
}

/// 发票抬头类型。
enum InvoiceTitleType {
  company('企业'),
  individual('个人');

  const InvoiceTitleType(this.label);

  final String label;
}

/// 发票类型。
enum InvoiceType {
  general('增值税普通发票', '普票'),
  special('增值税专用发票', '专票');

  const InvoiceType(this.label, this.shortLabel);

  final String label;
  final String shortLabel;
}

/// 开票记录状态。
abstract final class InvoiceStatus {
  static const pending = '待审核';
  static const processing = '开票中';
  static const completed = '已完成';
  static const rejected = '已驳回';
  static const voided = '已作废';
}

/// 一条开票或开票申请记录。
class InvoiceRecord {
  const InvoiceRecord({
    required this.id,
    required this.tenantName,
    required this.appliedAt,
    required this.amount,
    required this.invoiceType,
    required this.title,
    required this.titleType,
    required this.taxpayerId,
    required this.email,
    required this.mode,
    required this.status,
    this.reviewNote = '',
    this.reviewedAt = '',
    this.remark = '',
  });

  final String id;
  final String tenantName;
  final String appliedAt;
  final int amount;
  final InvoiceType invoiceType;
  final String title;
  final InvoiceTitleType titleType;
  final String taxpayerId;
  final String email;
  final InvoiceApplicationMode mode;
  final String status;
  final String reviewNote;
  final String reviewedAt;
  final String remark;

  bool get isVoided => status == InvoiceStatus.voided;

  bool get isPending => status == InvoiceStatus.pending;

  bool get isRejected => status == InvoiceStatus.rejected;

  bool get canDownload => status == InvoiceStatus.completed;

  bool get canVoid =>
      status == InvoiceStatus.processing || status == InvoiceStatus.completed;

  bool get canComplete => status == InvoiceStatus.processing;

  InvoiceRecord copyWith({
    String? status,
    String? reviewNote,
    String? reviewedAt,
    String? remark,
  }) {
    return InvoiceRecord(
      id: id,
      tenantName: tenantName,
      appliedAt: appliedAt,
      amount: amount,
      invoiceType: invoiceType,
      title: title,
      titleType: titleType,
      taxpayerId: taxpayerId,
      email: email,
      mode: mode,
      status: status ?? this.status,
      reviewNote: reviewNote ?? this.reviewNote,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      remark: remark ?? this.remark,
    );
  }
}

/// 开票申请草稿。
class InvoiceApplicationDraft {
  const InvoiceApplicationDraft({
    required this.tenantName,
    required this.mode,
    required this.amount,
    required this.email,
    required this.titleType,
    required this.invoiceType,
    required this.title,
    required this.taxpayerId,
    this.remark = '',
  });

  final String tenantName;
  final InvoiceApplicationMode mode;
  final int amount;
  final String email;
  final InvoiceTitleType titleType;
  final InvoiceType invoiceType;
  final String title;
  final String taxpayerId;
  final String remark;
}

/// 单一收款类型的策略覆盖项。
class CollectionMethodRuleConfig {
  const CollectionMethodRuleConfig({
    this.useGlobalStrategy = true,
    this.minRechargeAmount = 10,
    this.maxRechargeAmount = 50000,
  });

  final bool useGlobalStrategy;
  final int minRechargeAmount;
  final int maxRechargeAmount;

  CollectionMethodRuleConfig copyWith({
    bool? useGlobalStrategy,
    int? minRechargeAmount,
    int? maxRechargeAmount,
  }) {
    return CollectionMethodRuleConfig(
      useGlobalStrategy: useGlobalStrategy ?? this.useGlobalStrategy,
      minRechargeAmount: minRechargeAmount ?? this.minRechargeAmount,
      maxRechargeAmount: maxRechargeAmount ?? this.maxRechargeAmount,
    );
  }
}

/// 单一付款类型的策略覆盖项。
class PayoutMethodRuleConfig {
  const PayoutMethodRuleConfig({
    this.useGlobalStrategy = true,
    this.payoutCycle = 'T+1',
    this.minPayoutAmount = 100,
    this.autoPayout = false,
  });

  final bool useGlobalStrategy;
  final String payoutCycle;
  final int minPayoutAmount;
  final bool autoPayout;

  PayoutMethodRuleConfig copyWith({
    bool? useGlobalStrategy,
    String? payoutCycle,
    int? minPayoutAmount,
    bool? autoPayout,
  }) {
    return PayoutMethodRuleConfig(
      useGlobalStrategy: useGlobalStrategy ?? this.useGlobalStrategy,
      payoutCycle: payoutCycle ?? this.payoutCycle,
      minPayoutAmount: minPayoutAmount ?? this.minPayoutAmount,
      autoPayout: autoPayout ?? this.autoPayout,
    );
  }
}

/// 支付规则：控制租户充值、平台付款与退款策略。
class PaymentRuleConfig {
  const PaymentRuleConfig({
    this.enabledMethods = const {'微信', '支付宝', '对公转账'},
    this.minRechargeAmount = 10,
    this.maxRechargeAmount = 50000,
    this.collectionMethodRules = const {},
    this.allowRefund = true,
    this.requireRefundReview = true,
    this.refundProcessingDays = 5,
    this.payoutMethods = const {'银行转账', '微信', '支付宝'},
    this.payoutCycle = 'T+1',
    this.minPayoutAmount = 100,
    this.autoPayout = false,
    this.payoutMethodRules = const {},
  });

  final Set<String> enabledMethods;
  final int minRechargeAmount;
  final int maxRechargeAmount;
  final Map<String, CollectionMethodRuleConfig> collectionMethodRules;
  final bool allowRefund;
  final bool requireRefundReview;
  final int refundProcessingDays;
  final Set<String> payoutMethods;
  final String payoutCycle;
  final int minPayoutAmount;
  final bool autoPayout;
  final Map<String, PayoutMethodRuleConfig> payoutMethodRules;

  PaymentRuleConfig copyWith({
    Set<String>? enabledMethods,
    int? minRechargeAmount,
    int? maxRechargeAmount,
    Map<String, CollectionMethodRuleConfig>? collectionMethodRules,
    bool? allowRefund,
    bool? requireRefundReview,
    int? refundProcessingDays,
    Set<String>? payoutMethods,
    String? payoutCycle,
    int? minPayoutAmount,
    bool? autoPayout,
    Map<String, PayoutMethodRuleConfig>? payoutMethodRules,
  }) {
    return PaymentRuleConfig(
      enabledMethods: enabledMethods ?? this.enabledMethods,
      minRechargeAmount: minRechargeAmount ?? this.minRechargeAmount,
      maxRechargeAmount: maxRechargeAmount ?? this.maxRechargeAmount,
      collectionMethodRules:
          collectionMethodRules ?? this.collectionMethodRules,
      allowRefund: allowRefund ?? this.allowRefund,
      requireRefundReview: requireRefundReview ?? this.requireRefundReview,
      refundProcessingDays: refundProcessingDays ?? this.refundProcessingDays,
      payoutMethods: payoutMethods ?? this.payoutMethods,
      payoutCycle: payoutCycle ?? this.payoutCycle,
      minPayoutAmount: minPayoutAmount ?? this.minPayoutAmount,
      autoPayout: autoPayout ?? this.autoPayout,
      payoutMethodRules: payoutMethodRules ?? this.payoutMethodRules,
    );
  }

  /// 获取某个收款类型最终生效的策略；未单独配置时继承全局策略。
  CollectionMethodRuleConfig effectiveCollectionRuleFor(String method) {
    final rule = collectionMethodRules[method];
    if (rule == null || rule.useGlobalStrategy) {
      return CollectionMethodRuleConfig(
        useGlobalStrategy: true,
        minRechargeAmount: minRechargeAmount,
        maxRechargeAmount: maxRechargeAmount,
      );
    }
    return rule;
  }

  /// 获取某个付款类型最终生效的策略；未单独配置时继承全局策略。
  PayoutMethodRuleConfig effectivePayoutRuleFor(String method) {
    final rule = payoutMethodRules[method];
    if (rule == null || rule.useGlobalStrategy) {
      return PayoutMethodRuleConfig(
        useGlobalStrategy: true,
        payoutCycle: payoutCycle,
        minPayoutAmount: minPayoutAmount,
        autoPayout: autoPayout,
      );
    }
    return rule;
  }
}

/// 开票策略：控制开票审核、开票周期与租户可选的开票类型。
class InvoiceRuleConfig {
  const InvoiceRuleConfig({
    this.requireReview = true,
    this.processingDays = 7,
    this.allowSpecialInvoice = true,
    this.allowPersonalTitle = true,
    this.allowConsumptionMode = true,
    this.requireCompanyTitleVerified = true,
    this.lockAfterSubmit = true,
  });

  final bool requireReview;
  final int processingDays;
  final bool allowSpecialInvoice;
  final bool allowPersonalTitle;
  final bool allowConsumptionMode;
  final bool requireCompanyTitleVerified;
  final bool lockAfterSubmit;

  InvoiceRuleConfig copyWith({
    bool? requireReview,
    int? processingDays,
    bool? allowSpecialInvoice,
    bool? allowPersonalTitle,
    bool? allowConsumptionMode,
    bool? requireCompanyTitleVerified,
    bool? lockAfterSubmit,
  }) {
    return InvoiceRuleConfig(
      requireReview: requireReview ?? this.requireReview,
      processingDays: processingDays ?? this.processingDays,
      allowSpecialInvoice: allowSpecialInvoice ?? this.allowSpecialInvoice,
      allowPersonalTitle: allowPersonalTitle ?? this.allowPersonalTitle,
      allowConsumptionMode: allowConsumptionMode ?? this.allowConsumptionMode,
      requireCompanyTitleVerified:
          requireCompanyTitleVerified ?? this.requireCompanyTitleVerified,
      lockAfterSubmit: lockAfterSubmit ?? this.lockAfterSubmit,
    );
  }
}

/// 充值账单、赠送账单与开票记录的统一共享状态。
///
/// 租户侧只读取当前租户的数据；平台商业运营默认跨租户查询，因此
/// 所有模型都显式携带 [RechargeBill.tenantName] / [InvoiceRecord.tenantName]。
class BillingInvoiceStore extends ChangeNotifier {
  BillingInvoiceStore({
    List<RechargeBill>? orders,
    List<SettlementBill>? settlementBills,
    List<SettlementOrderRecord>? settlementOrders,
    List<InvoiceRecord>? invoiceRecords,
    List<RefundRequest>? refundRequests,
    List<BalanceAdjustmentRecord>? balanceAdjustments,
    List<BalanceLedgerEntry>? balanceLedgerEntries,
    List<String>? tenantNames,
    Map<String, int>? consumedAmounts,
    Map<String, int>? depositBalances,
    Map<String, int>? salesSettlementBalances,
    Map<String, int>? promotionIncomeBalances,
    Map<String, int>? balanceDeductions,
    PaymentRuleConfig? paymentRules,
    InvoiceRuleConfig? invoiceRules,
    ConsoleActivityStore? activityStore,
    DateTime Function()? clock,
  }) : orders = List.of(orders ?? initialRechargeBills),
       settlementBills = List.of(settlementBills ?? initialSettlementBills),
       settlementOrders = List.of(
         settlementOrders ?? initialSettlementOrders,
       ),
       invoiceRecords = List.of(invoiceRecords ?? initialInvoiceRecords),
       refundRequests = List.of(refundRequests ?? initialRefundRequests),
       balanceAdjustments = List.of(balanceAdjustments ?? const []),
       balanceLedgerEntries = List.of(balanceLedgerEntries ?? const []),
       tenantNames = List.unmodifiable(
         tenantNames ?? initialBillingTenantNames,
       ),
       consumedAmounts = Map.of(consumedAmounts ?? initialConsumedAmounts),
       depositBalances = Map.of(depositBalances ?? initialDepositBalances),
       salesSettlementBalances = Map.of(
         salesSettlementBalances ?? initialSalesSettlementBalances,
       ),
       promotionIncomeBalances = Map.of(
         promotionIncomeBalances ?? initialPromotionIncomeBalances,
       ),
       balanceDeductions = Map.of(balanceDeductions ?? const {}),
       paymentRules = paymentRules ?? const PaymentRuleConfig(),
       invoiceRules = invoiceRules ?? const InvoiceRuleConfig(),
       activityStore = activityStore ?? ConsoleActivityStore.shared,
       _clock = clock ?? DateTime.now {
    if (balanceLedgerEntries == null) {
      _seedBalanceLedger();
    }
  }

  static final BillingInvoiceStore shared = BillingInvoiceStore();

  final List<RechargeBill> orders;
  final List<SettlementBill> settlementBills;
  final List<SettlementOrderRecord> settlementOrders;
  final List<InvoiceRecord> invoiceRecords;
  final List<RefundRequest> refundRequests;
  final List<BalanceAdjustmentRecord> balanceAdjustments;
  final List<BalanceLedgerEntry> balanceLedgerEntries;
  final List<String> tenantNames;
  final Map<String, int> consumedAmounts;
  final Map<String, int> depositBalances;
  final Map<String, int> salesSettlementBalances;
  final Map<String, int> promotionIncomeBalances;
  final Map<String, int> balanceDeductions;
  PaymentRuleConfig paymentRules;
  InvoiceRuleConfig invoiceRules;
  final ConsoleActivityStore activityStore;
  final DateTime Function() _clock;

  int _invoiceSequence = 1000;
  int _refundSequence = 1000;
  int _rechargeSequence = 1000;
  int _settlementSequence = 1000;
  int _balanceAdjustmentSequence = 1000;
  int _balanceLedgerSequence = 1000;

  List<RechargeBill> billsFor({
    String? tenantName,
    RechargeBillKind? kind,
    String? status,
    String? query,
  }) {
    final keyword = query?.trim().toLowerCase() ?? '';
    final records = orders.where((bill) {
      if (tenantName != null && bill.tenantName != tenantName) return false;
      if (kind != null && bill.kind != kind) return false;
      if (status != null && status != '全部' && bill.status != status) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return [
        bill.id,
        bill.tenantName,
        bill.status,
        bill.method,
        bill.payerName,
        bill.bankSerial,
        bill.remark,
        bill.applicationName,
        bill.amount.toString(),
        bill.createdAt,
      ].any((value) => value.toLowerCase().contains(keyword));
    }).toList();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  List<SettlementBill> settlementBillsFor({
    String? tenantName,
    String? status,
    String? query,
  }) {
    final keyword = query?.trim().toLowerCase() ?? '';
    final records = settlementBills.where((bill) {
      if (tenantName != null && bill.tenantName != tenantName) return false;
      if (status != null && status != '全部' && bill.status != status) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return [
        bill.id,
        bill.tenantName,
        bill.status,
        bill.method,
        bill.cycle,
        bill.remark,
        bill.applicationName,
        bill.amount.toString(),
        bill.createdAt,
      ].any((value) => value.toLowerCase().contains(keyword));
    }).toList();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  /// 查询可用于提现结算的订单依据。
  List<SettlementOrderRecord> settlementOrdersFor({
    String? tenantName,
    String? applicationId,
    String? applicationName,
  }) {
    final normalizedApplication = applicationName == null
        ? null
        : _normalizedApplicationName(applicationName);
    final records = settlementOrders.where((order) {
      if (order.status != '已完成结算') return false;
      if (tenantName != null && order.tenantName != tenantName) return false;
      if (applicationId != null && order.applicationId != applicationId) {
        return false;
      }
      if (normalizedApplication != null &&
          order.applicationName != normalizedApplication) {
        return false;
      }
      return true;
    }).toList();
    records.sort((a, b) => b.settledAt.compareTo(a.settledAt));
    return records;
  }

  /// 计算指定结算主体当前可收款的金额。
  ///
  /// 订阅应用仅统计已完成结算的订单，并扣除未取消的提现申请；
  /// 控制台使用当前账户余额，并扣除审核中、待付款的控制台申请。
  int availableReceivableAmount(String tenantName, String applicationName) {
    final normalizedApplication = _normalizedApplicationName(applicationName);
    if (_isConsoleApplication(normalizedApplication)) {
      final reserved = settlementBills
          .where(
            (bill) =>
                bill.tenantName == tenantName &&
                _isConsoleApplication(
                  _normalizedApplicationName(bill.applicationName),
                ) &&
                (bill.isProcessing || bill.isApproved),
          )
          .fold(0, (total, bill) => total + bill.amount);
      final available = accountBalance(tenantName) - reserved;
      return available > 0 ? available : 0;
    }
    final orderTotal = settlementOrdersFor(
      tenantName: tenantName,
      applicationName: normalizedApplication,
    ).fold(0, (total, order) => total + order.amount);
    final reserved = settlementBills
        .where(
          (bill) =>
              bill.tenantName == tenantName &&
              _normalizedApplicationName(bill.applicationName) ==
                  normalizedApplication &&
              bill.status != SettlementBillStatus.cancelled,
        )
        .fold(0, (total, bill) => total + bill.amount);
    final available = orderTotal - reserved;
    return available > 0 ? available : 0;
  }

  List<InvoiceRecord> invoicesFor({
    String? tenantName,
    String? status,
    String? query,
  }) {
    final keyword = query?.trim().toLowerCase() ?? '';
    final records = invoiceRecords.where((record) {
      if (tenantName != null && record.tenantName != tenantName) return false;
      if (status != null && status != '全部' && record.status != status) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return [
        record.id,
        record.tenantName,
        record.title,
        record.status,
        record.taxpayerId,
        record.remark,
      ].any((value) => value.toLowerCase().contains(keyword));
    }).toList();
    records.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    return records;
  }

  List<RefundRequest> refundRequestsFor({
    String? tenantName,
    String? status,
    String? query,
  }) {
    final keyword = query?.trim().toLowerCase() ?? '';
    final records = refundRequests.where((request) {
      if (tenantName != null && request.tenantName != tenantName) return false;
      if (status != null && status != '全部' && request.status != status) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return [
        request.id,
        request.tenantName,
        request.reason,
        request.status,
        request.amount.toString(),
        request.reviewNote,
        request.applicationName,
      ].any((value) => value.toLowerCase().contains(keyword));
    }).toList();
    records.sort((a, b) => b.appliedAt.compareTo(a.appliedAt));
    return records;
  }

  /// 查询余额流水；平台侧可跨租户查询，租户侧应固定传入当前租户。
  List<BalanceLedgerEntry> balanceLedgerFor({
    String? tenantName,
    BalanceLedgerDirection? direction,
    BalanceLedgerBusinessType? businessType,
    String? query,
  }) {
    final keyword = query?.trim().toLowerCase() ?? '';
    final records = balanceLedgerEntries.where((entry) {
      if (tenantName != null && entry.tenantName != tenantName) return false;
      if (direction != null && entry.direction != direction) return false;
      if (businessType != null && entry.businessType != businessType) {
        return false;
      }
      if (keyword.isEmpty) return true;
      return [
        entry.id,
        entry.tenantName,
        entry.occurredAt,
        entry.direction.label,
        entry.businessType.label,
        entry.applicationName,
        entry.relatedOrderId,
        entry.channel,
        entry.remark,
        entry.amount.toString(),
        entry.balanceBefore.toString(),
        entry.balanceAfter.toString(),
      ].any((value) => value.toLowerCase().contains(keyword));
    }).toList();
    records.sort((a, b) {
      final byTime = b.occurredAt.compareTo(a.occurredAt);
      if (byTime != 0) return byTime;
      return b.id.compareTo(a.id);
    });
    return records;
  }

  /// 查询商业运营余额调整单。
  List<BalanceAdjustmentRecord> balanceAdjustmentsFor({
    String? tenantName,
    BalanceAdjustmentDirection? direction,
    String? query,
  }) {
    final keyword = query?.trim().toLowerCase() ?? '';
    final records = balanceAdjustments.where((record) {
      if (tenantName != null && record.tenantName != tenantName) return false;
      if (direction != null && record.direction != direction) return false;
      if (keyword.isEmpty) return true;
      return [
        record.id,
        record.tenantName,
        record.adjustedAt,
        record.direction.label,
        record.applicationName,
        record.reason,
        record.referenceNo,
        record.operatorName,
        record.remark,
        record.amount.toString(),
        record.balanceBefore.toString(),
        record.balanceAfter.toString(),
      ].any((value) => value.toLowerCase().contains(keyword));
    }).toList();
    records.sort((a, b) {
      final byTime = b.adjustedAt.compareTo(a.adjustedAt);
      if (byTime != 0) return byTime;
      return b.id.compareTo(a.id);
    });
    return records;
  }

  /// 当前租户已保存的企业抬头，按名称去重并保留最近一次信息。
  ///
  /// 抬头来源于该租户已经提交过的企业开票申请，可直接用于再次开票。
  List<InvoiceRecord> savedCompanyTitleRecords(String tenantName) {
    final seen = <String>{};
    return invoicesFor(tenantName: tenantName)
        .where(
          (record) =>
              record.titleType == InvoiceTitleType.company &&
              record.title.trim().isNotEmpty &&
              record.taxpayerId.trim().isNotEmpty,
        )
        .where((record) => seen.add(record.title.trim().toLowerCase()))
        .toList(growable: false);
  }

  List<RechargeBill> get refundableBills {
    if (!paymentRules.allowRefund) return const [];
    final records = orders.where(_isBillRefundEligible).toList();
    records.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return records;
  }

  int refundableAmount(String tenantName) {
    if (!paymentRules.allowRefund) return 0;
    final eligibleRecharge = orders
        .where(
          (bill) =>
              bill.tenantName == tenantName && _isBillRefundEligible(bill),
        )
        .fold(0, (total, bill) => total + bill.amount);
    final rechargeAvailable =
        rechargeTotal(tenantName) -
        consumedTotal(tenantName) -
        invoicedTotal(tenantName);
    final occupiedByRefund = refundRequests
        .where(
          (request) =>
              request.tenantName == tenantName &&
              request.status != RefundRequestStatus.rejected,
        )
        .fold(0, (total, request) => total + request.amount);
    final currentBalance = accountBalance(tenantName);
    final cappedRechargeAvailable = rechargeAvailable < currentBalance
        ? rechargeAvailable
        : currentBalance;
    final base = cappedRechargeAvailable < eligibleRecharge
        ? cappedRechargeAvailable
        : eligibleRecharge;
    final remaining = base - occupiedByRefund;
    return remaining < 0 ? 0 : remaining;
  }

  bool hasPendingRefund(String tenantName) {
    return refundRequests.any(
      (request) =>
          request.tenantName == tenantName &&
          (request.status == RefundRequestStatus.pending ||
              request.status == RefundRequestStatus.processing),
    );
  }

  int rechargeTotal(String tenantName) {
    return orders
        .where(
          (bill) =>
              bill.tenantName == tenantName &&
              bill.kind == RechargeBillKind.recharge &&
              bill.isSuccess,
        )
        .fold(0, (total, bill) => total + bill.amount);
  }

  int giftTotal(String tenantName) {
    return orders
        .where(
          (bill) =>
              bill.tenantName == tenantName &&
              bill.kind == RechargeBillKind.gift &&
              bill.isSuccess,
        )
        .fold(0, (total, bill) => total + bill.amount);
  }

  /// 当前账户可用余额：充值 + 赠送 + 其他收入 - 消耗 - 开票占用 - 其他占用。
  int accountBalance(String tenantName) {
    final remaining =
        rechargeTotal(tenantName) +
        giftTotal(tenantName) +
        depositBalance(tenantName) +
        salesSettlementBalance(tenantName) +
        promotionIncomeBalance(tenantName) +
        balanceAdjustmentTotal(tenantName) -
        consumedTotal(tenantName) -
        invoicedTotal(tenantName) -
        balanceDeduction(tenantName) -
        reservedRefundAmount(tenantName) -
        completedRefundTotal(tenantName);
    return remaining < 0 ? 0 : remaining;
  }

  int consumedTotal(String tenantName) {
    return consumedAmounts[tenantName] ?? 0;
  }

  int depositBalance(String tenantName) {
    return depositBalances[tenantName] ?? 0;
  }

  int salesSettlementBalance(String tenantName) {
    return salesSettlementBalances[tenantName] ?? 0;
  }

  int promotionIncomeBalance(String tenantName) {
    return promotionIncomeBalances[tenantName] ?? 0;
  }

  int balanceDeduction(String tenantName) {
    return balanceDeductions[tenantName] ?? 0;
  }

  /// 将某类余额构成按所属应用拆分。
  ///
  /// 未填写应用或仍使用默认“租户空间”的费用归入当前租户控制台。
  Map<String, int> balanceApplicationBreakdown(
    String tenantName,
    BalanceLedgerBusinessType businessType, {
    int? expectedTotal,
    BalanceLedgerDirection? direction,
  }) {
    final breakdown = <String, int>{};
    var mappedTotal = 0;
    for (final entry in balanceLedgerEntries) {
      if (entry.tenantName != tenantName ||
          entry.businessType != businessType ||
          (direction != null && entry.direction != direction)) {
        continue;
      }
      final application = _normalizedApplicationName(entry.applicationName);
      breakdown.update(
        application,
        (total) => total + entry.amount,
        ifAbsent: () => entry.amount,
      );
      mappedTotal += entry.amount;
    }
    if (expectedTotal != null) {
      final unmapped = expectedTotal - mappedTotal;
      if (unmapped > 0) {
        breakdown.update(
          '租户空间',
          (total) => total + unmapped,
          ifAbsent: () => unmapped,
        );
      }
    }
    return Map.unmodifiable(breakdown);
  }

  /// 余额支付扣减按所属应用拆分，供余额构成和平台余额页展示。
  Map<String, int> balancePaymentBreakdown(String tenantName) {
    return balanceApplicationBreakdown(
      tenantName,
      BalanceLedgerBusinessType.balancePayment,
      expectedTotal: balanceDeduction(tenantName),
      direction: BalanceLedgerDirection.expense,
    );
  }

  /// 商业运营余额调整净额：调增为正，调减为负。
  int balanceAdjustmentTotal(String tenantName) {
    return balanceAdjustments
        .where((record) => record.tenantName == tenantName)
        .fold(0, (total, record) => total + record.signedAmount);
  }

  /// 商业运营余额调整净额按所属应用拆分。
  Map<String, int> balanceAdjustmentBreakdown(String tenantName) {
    final breakdown = <String, int>{};
    for (final record in balanceAdjustments) {
      if (record.tenantName != tenantName) continue;
      final application = _normalizedApplicationName(record.applicationName);
      breakdown.update(
        application,
        (total) => total + record.signedAmount,
        ifAbsent: () => record.signedAmount,
      );
    }
    breakdown.removeWhere((_, amount) => amount == 0);
    return Map.unmodifiable(breakdown);
  }

  /// 退款待审核或处理中时暂时占用的余额。
  int reservedRefundAmount(String tenantName) {
    return refundRequests
        .where(
          (request) =>
              request.tenantName == tenantName &&
              (request.status == RefundRequestStatus.pending ||
                  request.status == RefundRequestStatus.processing),
        )
        .fold(0, (total, request) => total + request.amount);
  }

  /// 已完成退款实际扣减的余额。
  int completedRefundTotal(String tenantName) {
    return refundRequests
        .where(
          (request) =>
              request.tenantName == tenantName &&
              request.status == RefundRequestStatus.completed,
        )
        .fold(0, (total, request) => total + request.actualAmount);
  }

  /// 待审核 + 开票中 + 已完成的金额；已驳回、已作废记录不计入占用。
  int invoicedTotal(String tenantName) {
    const occupiedStatuses = {
      InvoiceStatus.pending,
      InvoiceStatus.processing,
      InvoiceStatus.completed,
    };
    return invoiceRecords
        .where(
          (record) =>
              record.tenantName == tenantName &&
              occupiedStatuses.contains(record.status),
        )
        .fold(0, (total, record) => total + record.amount);
  }

  int availableInvoiceAmount(String tenantName, InvoiceApplicationMode mode) {
    final base = switch (mode) {
      InvoiceApplicationMode.recharge => rechargeTotal(tenantName),
      InvoiceApplicationMode.consumption => consumedTotal(tenantName),
    };
    final remaining = base - invoicedTotal(tenantName);
    return remaining < 0 ? 0 : remaining;
  }

  int availableRechargeAmount(String tenantName) {
    return availableInvoiceAmount(tenantName, InvoiceApplicationMode.recharge);
  }

  int availableConsumptionAmount(String tenantName) {
    return availableInvoiceAmount(
      tenantName,
      InvoiceApplicationMode.consumption,
    );
  }

  InvoiceRecord applyInvoice(InvoiceApplicationDraft draft) {
    final title = draft.title.trim();
    final email = draft.email.trim();
    final taxpayerId = draft.taxpayerId.trim();
    final remark = draft.remark.trim();
    if (draft.mode == InvoiceApplicationMode.consumption &&
        !invoiceRules.allowConsumptionMode) {
      throw ArgumentError('当前开票策略未开启按消耗金额开票');
    }
    if (draft.invoiceType == InvoiceType.special &&
        !invoiceRules.allowSpecialInvoice) {
      throw ArgumentError('当前开票策略未开启增值税专用发票');
    }
    if (draft.titleType == InvoiceTitleType.individual &&
        !invoiceRules.allowPersonalTitle) {
      throw ArgumentError('当前开票策略未开启个人抬头');
    }
    if (title.isEmpty) {
      throw ArgumentError.value(draft.title, 'title', '发票抬头不能为空');
    }
    if (email.isEmpty) {
      throw ArgumentError.value(draft.email, 'email', '接收邮箱不能为空');
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw ArgumentError.value(draft.email, 'email', '接收邮箱格式不正确');
    }
    if (draft.titleType == InvoiceTitleType.company) {
      if (taxpayerId.isEmpty) {
        throw ArgumentError.value(
          draft.taxpayerId,
          'taxpayerId',
          '企业抬头必须填写纳税人识别号',
        );
      }
      if (!RegExp(r'^[A-Za-z0-9]{15,20}$').hasMatch(taxpayerId)) {
        throw ArgumentError.value(
          draft.taxpayerId,
          'taxpayerId',
          '纳税人识别号应为 15-20 位字母或数字',
        );
      }
    }
    if (draft.titleType == InvoiceTitleType.individual &&
        draft.invoiceType == InvoiceType.special) {
      throw ArgumentError('个人抬头不能开具增值税专用发票');
    }
    if (draft.amount <= 0) {
      throw ArgumentError.value(draft.amount, 'amount', '开票金额必须大于 0');
    }
    final available = availableInvoiceAmount(draft.tenantName, draft.mode);
    if (draft.amount > available) {
      throw StateError('开票金额超过可开票金额');
    }

    final now = _clock();
    final balanceBefore = accountBalance(draft.tenantName);
    final appliedAt = _formatDateTime(now);
    final requiresReview = invoiceRules.requireReview;
    _invoiceSequence++;
    final record = InvoiceRecord(
      id: '2633${now.year}${_invoiceSequence.toString().padLeft(15, '0')}',
      tenantName: draft.tenantName,
      appliedAt: appliedAt,
      amount: draft.amount,
      invoiceType: draft.invoiceType,
      title: title,
      titleType: draft.titleType,
      taxpayerId: draft.titleType == InvoiceTitleType.company ? taxpayerId : '',
      email: email,
      mode: draft.mode,
      status: requiresReview ? InvoiceStatus.pending : InvoiceStatus.processing,
      reviewedAt: requiresReview ? '' : appliedAt,
      remark: remark,
    );
    invoiceRecords.insert(0, record);
    _appendLedgerChange(
      tenantName: draft.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.freeze,
      businessType: BalanceLedgerBusinessType.invoiceOccupation,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(draft.tenantName),
      relatedOrderId: record.id,
      channel: '发票',
      remark: '${record.mode.label} · ${record.title}',
    );
    activityStore.record(
      icon: Icons.request_quote_outlined,
      title: '提交开票申请',
      description: '${draft.tenantName} · ¥ ${draft.amount} · $title',
      tenantName: draft.tenantName,
    );
    notifyListeners();
    return record;
  }

  void voidInvoice(String id) {
    final index = invoiceRecords.indexWhere((record) => record.id == id);
    if (index < 0) return;
    final record = invoiceRecords[index];
    if (!record.canVoid) return;
    final now = _clock();
    final balanceBefore = accountBalance(record.tenantName);
    invoiceRecords[index] = record.copyWith(
      status: InvoiceStatus.voided,
      reviewedAt: _formatDateTime(now),
    );
    _appendLedgerChange(
      tenantName: record.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.unfreeze,
      businessType: BalanceLedgerBusinessType.invoiceRelease,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(record.tenantName),
      relatedOrderId: record.id,
      channel: '发票',
      remark: '开票记录作废，释放占用额度',
    );
    activityStore.record(
      icon: Icons.block_outlined,
      title: '开票记录作废',
      description:
          '${record.tenantName} · ${record.title} · ¥ ${record.amount}',
      tenantName: record.tenantName,
    );
    notifyListeners();
  }

  void refundBill(String id) {
    if (!paymentRules.allowRefund) return;
    final index = orders.indexWhere((bill) => bill.id == id);
    if (index < 0) return;
    final bill = orders[index];
    if (!bill.canRefund) return;
    final now = _clock();
    final balanceBefore = accountBalance(bill.tenantName);
    orders[index] = bill.copyWith(
      status: RechargeBillStatus.refunded,
      reviewedAt: _formatDateTime(now),
    );
    _appendLedgerChange(
      tenantName: bill.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.expense,
      businessType: BalanceLedgerBusinessType.refund,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(bill.tenantName),
      applicationName: bill.applicationName,
      relatedOrderId: bill.id,
      channel: bill.method,
      remark: '充值账单退款',
    );
    activityStore.record(
      icon: Icons.currency_yen_outlined,
      title: '发起充值退款',
      description: '${bill.tenantName} · ¥ ${bill.amount}',
      tenantName: bill.tenantName,
    );
    notifyListeners();
  }

  /// 按当前收款策略完成账户在线充值，并生成一条充值账单。
  RechargeBill submitRecharge({
    required String tenantName,
    required int amount,
    required String method,
  }) {
    if (method == '对公转账') {
      throw StateError('对公转账请提交收款确认');
    }
    if (!paymentRules.enabledMethods.contains(method)) {
      throw StateError('当前收款策略未开启该支付方式');
    }
    final rule = paymentRules.effectiveCollectionRuleFor(method);
    if (amount < rule.minRechargeAmount) {
      throw StateError('单笔充值金额不能低于 ¥ ${rule.minRechargeAmount}');
    }
    if (amount > rule.maxRechargeAmount) {
      throw StateError('单笔充值金额不能超过 ¥ ${rule.maxRechargeAmount}');
    }
    final now = _clock();
    final balanceBefore = accountBalance(tenantName);
    _rechargeSequence++;
    final bill = RechargeBill(
      id: 'RC${now.year}${_rechargeSequence.toString().padLeft(12, '0')}',
      tenantName: tenantName,
      kind: RechargeBillKind.recharge,
      amount: amount,
      status: RechargeBillStatus.success,
      method: method,
      createdAt: _formatDateTime(now),
    );
    orders.insert(0, bill);
    _appendLedgerChange(
      tenantName: tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.income,
      businessType: BalanceLedgerBusinessType.recharge,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(tenantName),
      applicationName: bill.applicationName,
      relatedOrderId: bill.id,
      channel: method,
      remark: '在线充值到账',
    );
    activityStore.record(
      icon: Icons.credit_card_outlined,
      title: '账户充值',
      description: '$tenantName · ¥ $amount · $method',
      tenantName: tenantName,
    );
    notifyListeners();
    return bill;
  }

  /// 提交对公转账收款确认，确认前不增加账户余额。
  RechargeBill submitBankTransfer({
    required String tenantName,
    required int amount,
    required String payerName,
    required String bankSerial,
    String remark = '',
  }) {
    if (!paymentRules.enabledMethods.contains('对公转账')) {
      throw StateError('当前收款策略未开启对公转账');
    }
    final rule = paymentRules.effectiveCollectionRuleFor('对公转账');
    if (amount < rule.minRechargeAmount) {
      throw StateError('单笔充值金额不能低于 ¥ ${rule.minRechargeAmount}');
    }
    if (amount > rule.maxRechargeAmount) {
      throw StateError('单笔充值金额不能超过 ¥ ${rule.maxRechargeAmount}');
    }
    if (payerName.trim().isEmpty) {
      throw ArgumentError.value(payerName, 'payerName', '付款户名不能为空');
    }
    if (bankSerial.trim().isEmpty) {
      throw ArgumentError.value(bankSerial, 'bankSerial', '银行流水号不能为空');
    }

    final now = _clock();
    _rechargeSequence++;
    final bill = RechargeBill(
      id: 'BT${now.year}${_rechargeSequence.toString().padLeft(12, '0')}',
      tenantName: tenantName,
      kind: RechargeBillKind.recharge,
      amount: amount,
      status: RechargeBillStatus.pending,
      method: '对公转账',
      createdAt: _formatDateTime(now),
      payerName: payerName.trim(),
      bankSerial: bankSerial.trim(),
      remittanceTime: _formatDateTime(now),
      remark: remark.trim(),
    );
    orders.insert(0, bill);
    activityStore.record(
      icon: Icons.account_balance_outlined,
      title: '提交对公转账',
      description: '$tenantName · ¥ $amount · ${bill.bankSerial}',
      tenantName: tenantName,
    );
    notifyListeners();
    return bill;
  }

  /// 提交租户收款申请，进入平台付款审核；成功后才计入收款账单。
  SettlementBill requestSettlement({
    required String tenantName,
    required int amount,
    required String method,
    String remark = '',
    String applicationName = '租户空间',
    String applicationId = '',
    List<String> settlementOrderIds = const [],
  }) {
    if (!paymentRules.payoutMethods.contains(method)) {
      throw StateError('当前付款策略未开启该收款方式');
    }
    final rule = paymentRules.effectivePayoutRuleFor(method);
    if (amount < rule.minPayoutAmount) {
      throw StateError('单笔收款申请不能低于 ¥ ${rule.minPayoutAmount}');
    }
    final normalizedApplication = _normalizedApplicationName(applicationName);
    final sourceOrders = settlementOrdersFor(
      tenantName: tenantName,
      applicationName: normalizedApplication,
    );
    final available = availableReceivableAmount(
      tenantName,
      normalizedApplication,
    );
    if (!_isConsoleApplication(normalizedApplication) &&
        sourceOrders.isEmpty) {
      throw StateError('$normalizedApplication 暂无可结算订单数据，不能发起提现');
    }
    if (available <= 0) {
      throw StateError('$normalizedApplication 当前无可收款金额');
    }
    if (amount > available) {
      throw StateError(
        '$normalizedApplication 可收款金额不足，当前最多可申请 ¥ $available',
      );
    }
    final resolvedApplicationId = applicationId.trim().isNotEmpty
        ? applicationId.trim()
        : sourceOrders.firstOrNull?.applicationId ??
              (_isConsoleApplication(normalizedApplication) ? 'console' : '');
    final resolvedOrderIds = settlementOrderIds.isEmpty
        ? sourceOrders.map((order) => order.id).toList(growable: false)
        : settlementOrderIds.toList(growable: false);

    final now = _clock();
    _settlementSequence++;
    final bill = SettlementBill(
      id: 'ST${now.year}${_settlementSequence.toString().padLeft(12, '0')}',
      tenantName: tenantName,
      amount: amount,
      status: SettlementBillStatus.processing,
      method: method,
      cycle: rule.payoutCycle,
      createdAt: _formatDateTime(now),
      remark: remark.trim(),
      applicationName: normalizedApplication,
      applicationId: resolvedApplicationId,
      settlementOrderIds: List.unmodifiable(resolvedOrderIds),
    );
    settlementBills.insert(0, bill);
    activityStore.record(
      icon: Icons.account_balance_wallet_outlined,
      title: '提交收款申请',
      description: '$tenantName · ¥ $amount · $method',
      tenantName: tenantName,
    );
    notifyListeners();
    return bill;
  }

  /// 租户批量撤销仍处于处理中的收款申请。
  int cancelSettlementRequests(Iterable<String> ids, {String? tenantName}) {
    final selected = ids.toSet();
    if (selected.isEmpty) {
      throw StateError('请选择需要撤销的收款申请');
    }
    final reviewedAt = _formatDateTime(_clock());
    var cancelledCount = 0;
    for (var index = 0; index < settlementBills.length; index++) {
      final bill = settlementBills[index];
      if (!selected.contains(bill.id) ||
          !bill.isProcessing ||
          (tenantName != null && bill.tenantName != tenantName)) {
        continue;
      }
      settlementBills[index] = bill.copyWith(
        status: SettlementBillStatus.cancelled,
        reviewNote: '租户撤销申请',
        reviewedAt: reviewedAt,
      );
      cancelledCount++;
    }
    if (cancelledCount == 0) {
      throw StateError('所选记录中没有可撤销的收款申请');
    }
    activityStore.record(
      icon: Icons.undo_rounded,
      title: '撤销收款申请',
      description: '$cancelledCount 笔收款申请已撤销',
    );
    notifyListeners();
    return cancelledCount;
  }

  /// 审核通过待审核的收款账单。
  void approveRechargeBill(String id, {String? note}) {
    final index = orders.indexWhere((bill) => bill.id == id);
    if (index < 0) return;
    final bill = orders[index];
    if (!bill.isPending) return;
    final now = _clock();
    final balanceBefore = accountBalance(bill.tenantName);
    orders[index] = bill.copyWith(
      status: RechargeBillStatus.success,
      reviewNote: note?.trim() ?? '',
      reviewedAt: _formatDateTime(now),
    );
    _appendLedgerChange(
      tenantName: bill.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.income,
      businessType: BalanceLedgerBusinessType.recharge,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(bill.tenantName),
      applicationName: bill.applicationName,
      relatedOrderId: bill.id,
      channel: bill.method,
      remark: '对公转账收款确认',
    );
    activityStore.record(
      icon: Icons.check_circle_outline_rounded,
      title: '收款确认通过',
      description: '${bill.tenantName} · ¥ ${bill.amount} · ${bill.method}',
      tenantName: bill.tenantName,
    );
    notifyListeners();
  }

  /// 按指定付款方式批量支付待付款申请，成功后进入付款账单。
  int payPayableBills(Iterable<String> ids, {String paymentMethod = '余额支付'}) {
    final selected = ids.toSet();
    if (selected.isEmpty) {
      throw StateError('请选择需要付款的申请');
    }
    final method = paymentMethod.trim();
    if (method.isEmpty) {
      throw ArgumentError.value(paymentMethod, 'paymentMethod', '付款方式不能为空');
    }
    final payable = <(int, RechargeBill)>[];
    for (var index = 0; index < orders.length; index++) {
      final bill = orders[index];
      if (selected.contains(bill.id) &&
          bill.status == RechargeBillStatus.payable) {
        payable.add((index, bill));
      }
    }
    if (payable.isEmpty) {
      throw StateError('所选记录中没有可付款的申请');
    }
    final tenantTotals = <String, int>{};
    for (final (_, bill) in payable) {
      tenantTotals.update(
        bill.tenantName,
        (total) => total + bill.amount,
        ifAbsent: () => bill.amount,
      );
    }
    if (method == '余额支付') {
      for (final entry in tenantTotals.entries) {
        final available = accountBalance(entry.key);
        if (available < entry.value) {
          throw StateError(
            '${entry.key}可用余额不足，需支付 ¥ ${entry.value}，当前可用 ¥ $available',
          );
        }
      }
    }
    final now = _clock();
    final reviewedAt = _formatDateTime(now);
    var paidAmount = 0;
    for (final (index, bill) in payable) {
      orders[index] = bill.copyWith(
        status: RechargeBillStatus.success,
        reviewedAt: reviewedAt,
        method: method,
      );
      paidAmount += bill.amount;
    }
    if (method == '余额支付') {
      final billsByTenant = <String, List<RechargeBill>>{};
      for (final (_, bill) in payable) {
        billsByTenant.putIfAbsent(bill.tenantName, () => []).add(bill);
      }
      for (final entry in tenantTotals.entries) {
        final balanceBefore = accountBalance(entry.key);
        balanceDeductions.update(
          entry.key,
          (value) => value + entry.value,
          ifAbsent: () => entry.value,
        );
        var runningBalance = balanceBefore;
        for (final bill in billsByTenant[entry.key] ?? const <RechargeBill>[]) {
          final balanceAfter = runningBalance - bill.amount;
          _appendLedgerChange(
            tenantName: bill.tenantName,
            occurredAt: now,
            direction: BalanceLedgerDirection.expense,
            businessType: BalanceLedgerBusinessType.balancePayment,
            balanceBefore: runningBalance,
            balanceAfter: balanceAfter,
            applicationName: bill.applicationName,
            relatedOrderId: bill.id,
            channel: method,
            remark: '${bill.kind.shortLabel} · ${bill.method}',
          );
          runningBalance = balanceAfter;
        }
      }
    }
    activityStore.record(
      icon: Icons.payments_outlined,
      title: '批量发起付款',
      description: '${payable.length} 笔 · 合计 ¥ $paidAmount · $method',
    );
    notifyListeners();
    return payable.length;
  }

  /// 商业运营针对特殊场景调整租户余额。
  ///
  /// 每次调整都会生成正式调整单，并同步写入余额流水；调减不能超过当前可用余额。
  BalanceAdjustmentRecord submitBalanceAdjustment({
    required String tenantName,
    required BalanceAdjustmentDirection direction,
    required int amount,
    required String reason,
    required String referenceNo,
    String applicationName = '租户空间',
    String remark = '',
    String operatorName = '平台财务管理员',
  }) {
    final normalizedTenant = tenantName.trim();
    if (!tenantNames.contains(normalizedTenant)) {
      throw ArgumentError.value(tenantName, 'tenantName', '所属租户不存在');
    }
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', '调整金额必须大于 0');
    }
    final normalizedReason = reason.trim();
    if (normalizedReason.isEmpty) {
      throw ArgumentError.value(reason, 'reason', '调整原因不能为空');
    }
    final normalizedReference = referenceNo.trim();
    if (normalizedReference.isEmpty) {
      throw ArgumentError.value(referenceNo, 'referenceNo', '审批单号不能为空');
    }
    final normalizedApplication = applicationName.trim().isEmpty
        ? '租户空间'
        : applicationName.trim();
    final normalizedRemark = remark.trim();
    final normalizedOperator = operatorName.trim().isEmpty
        ? '平台财务管理员'
        : operatorName.trim();

    final balanceBefore = accountBalance(normalizedTenant);
    if (direction == BalanceAdjustmentDirection.decrease &&
        amount > balanceBefore) {
      throw StateError('调减金额不能超过当前可用余额 ¥ $balanceBefore');
    }

    final now = _clock();
    _balanceAdjustmentSequence++;
    final balanceAfter = direction.increasesBalance
        ? balanceBefore + amount
        : balanceBefore - amount;
    final record = BalanceAdjustmentRecord(
      id:
          'BA${now.year}'
          '${_balanceAdjustmentSequence.toString().padLeft(12, '0')}',
      tenantName: normalizedTenant,
      adjustedAt: _formatDateTime(now),
      direction: direction,
      amount: amount,
      balanceBefore: balanceBefore,
      balanceAfter: balanceAfter,
      applicationName: normalizedApplication,
      reason: normalizedReason,
      referenceNo: normalizedReference,
      operatorName: normalizedOperator,
      remark: normalizedRemark,
    );
    balanceAdjustments.insert(0, record);
    final ledgerRemark = [
      normalizedReference,
      normalizedReason,
      normalizedRemark,
    ].where((value) => value.isNotEmpty).join(' · ');
    _appendLedgerChange(
      tenantName: normalizedTenant,
      occurredAt: now,
      direction: direction.increasesBalance
          ? BalanceLedgerDirection.income
          : BalanceLedgerDirection.expense,
      businessType: BalanceLedgerBusinessType.manualAdjustment,
      balanceBefore: balanceBefore,
      balanceAfter: balanceAfter,
      applicationName: normalizedApplication,
      relatedOrderId: record.id,
      channel: '余额调整',
      remark: ledgerRemark,
    );
    activityStore.record(
      icon: direction.increasesBalance
          ? Icons.add_circle_outline_rounded
          : Icons.remove_circle_outline_rounded,
      title: '余额${direction.label}',
      description:
          '$normalizedTenant · ¥ $amount · $normalizedReference · '
          '$normalizedReason',
      tenantName: normalizedTenant,
    );
    notifyListeners();
    return record;
  }

  /// 驳回待审核的收款账单。
  void rejectRechargeBill(String id, {required String reason}) {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(reason, 'reason', '驳回原因不能为空');
    }
    final index = orders.indexWhere((bill) => bill.id == id);
    if (index < 0) return;
    final bill = orders[index];
    if (!bill.isPending) return;
    orders[index] = bill.copyWith(
      status: RechargeBillStatus.cancelled,
      reviewNote: trimmed,
      reviewedAt: _formatDateTime(_clock()),
    );
    activityStore.record(
      icon: Icons.block_outlined,
      title: '对公转账退回',
      description: '${bill.tenantName} · ¥ ${bill.amount} · $trimmed',
      tenantName: bill.tenantName,
    );
    notifyListeners();
  }

  /// 审核通过处理中的付款结算账单。
  void approveSettlementBill(String id, {String? note}) {
    final index = settlementBills.indexWhere((bill) => bill.id == id);
    if (index < 0) return;
    final bill = settlementBills[index];
    if (!bill.isProcessing) return;
    settlementBills[index] = bill.copyWith(
      status: SettlementBillStatus.approved,
      reviewNote: note?.trim() ?? '',
      reviewedAt: _formatDateTime(_clock()),
    );
    activityStore.record(
      icon: Icons.check_circle_outline_rounded,
      title: '付款审核通过',
      description: '${bill.tenantName} · ¥ ${bill.amount} · ${bill.method}',
      tenantName: bill.tenantName,
    );
    notifyListeners();
  }

  /// 对付款审核通过的结算账单批量发起付款，成功后进入付款账单。
  int batchPaySettlementBills(Iterable<String> ids, {String? paymentMethod}) {
    final selected = ids.toSet();
    if (selected.isEmpty) {
      throw StateError('请选择需要付款的记录');
    }
    final normalizedMethod = paymentMethod?.trim() ?? '';
    if (normalizedMethod.isNotEmpty &&
        !paymentRules.payoutMethods.contains(normalizedMethod)) {
      throw StateError('当前付款策略未开启该付款方式');
    }

    final now = _clock();
    final paidAt = _formatDateTime(now);
    var count = 0;
    var totalAmount = 0;
    for (var index = 0; index < settlementBills.length; index++) {
      final bill = settlementBills[index];
      if (!selected.contains(bill.id) || !bill.isApproved) continue;
      settlementBills[index] = bill.copyWith(
        status: SettlementBillStatus.success,
        method: normalizedMethod.isEmpty ? null : normalizedMethod,
        reviewedAt: paidAt,
      );
      count++;
      totalAmount += bill.amount;
    }
    if (count == 0) {
      throw StateError('所选记录中没有待付款项目');
    }
    activityStore.record(
      icon: Icons.payments_outlined,
      title: '批量付款',
      description:
          '$count 笔 · 合计 ¥ $totalAmount'
          '${normalizedMethod.isEmpty ? '' : ' · $normalizedMethod'}',
    );
    notifyListeners();
    return count;
  }

  /// 驳回处理中的付款结算账单。
  void rejectSettlementBill(String id, {required String reason}) {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(reason, 'reason', '驳回原因不能为空');
    }
    final index = settlementBills.indexWhere((bill) => bill.id == id);
    if (index < 0) return;
    final bill = settlementBills[index];
    if (!bill.isProcessing) return;
    settlementBills[index] = bill.copyWith(
      status: SettlementBillStatus.cancelled,
      reviewNote: trimmed,
      reviewedAt: _formatDateTime(_clock()),
    );
    activityStore.record(
      icon: Icons.block_outlined,
      title: '付款审核驳回',
      description: '${bill.tenantName} · ¥ ${bill.amount} · $trimmed',
      tenantName: bill.tenantName,
    );
    notifyListeners();
  }

  /// 提交账号级退款申请；默认退还当前全部可退余额。
  RefundRequest requestRefund({
    required String tenantName,
    int? amount,
    String reason = '',
  }) {
    if (!paymentRules.allowRefund) {
      throw StateError('当前支付规则未开启退款');
    }
    if (hasPendingRefund(tenantName)) {
      throw StateError('当前账号已有一笔处理中的退款申请');
    }
    final available = refundableAmount(tenantName);
    final requestedAmount = amount ?? available;
    if (requestedAmount <= 0) {
      throw StateError('当前暂无可退款金额');
    }
    if (requestedAmount > available) {
      throw StateError('申请退款金额不能超过当前可退款金额');
    }

    final now = _clock();
    final balanceBefore = accountBalance(tenantName);
    _refundSequence++;
    final request = RefundRequest(
      id: 'RF${now.year}${_refundSequence.toString().padLeft(12, '0')}',
      tenantName: tenantName,
      appliedAt: _formatDateTime(now),
      amount: requestedAmount,
      reason: reason.trim(),
      status: paymentRules.requireRefundReview
          ? RefundRequestStatus.pending
          : RefundRequestStatus.processing,
    );
    refundRequests.insert(0, request);
    _appendLedgerChange(
      tenantName: tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.freeze,
      businessType: BalanceLedgerBusinessType.refund,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(tenantName),
      applicationName: request.applicationName,
      relatedOrderId: request.id,
      channel: '原路退回',
      remark: request.reason.isEmpty ? '退款申请占用余额' : request.reason,
    );
    activityStore.record(
      icon: Icons.currency_yen_outlined,
      title: '提交退款申请',
      description: '$tenantName · ¥ $requestedAmount',
      tenantName: tenantName,
    );
    notifyListeners();
    return request;
  }

  /// 审核通过退款申请，进入退款处理中状态。
  void approveRefundRequest(String id, {String? note}) {
    final index = refundRequests.indexWhere((request) => request.id == id);
    if (index < 0) return;
    final request = refundRequests[index];
    if (!request.canApprove) return;
    refundRequests[index] = request.copyWith(
      status: RefundRequestStatus.processing,
      reviewNote: note?.trim() ?? '',
      reviewedAt: _formatDateTime(_clock()),
    );
    activityStore.record(
      icon: Icons.check_circle_outline_rounded,
      title: '退款申请通过',
      description:
          '${request.tenantName} · ¥ ${request.amount} · ${request.id}',
      tenantName: request.tenantName,
    );
    notifyListeners();
  }

  /// 完成退款申请，记录实际到账金额。
  void completeRefundRequest(String id, {int? actualAmount}) {
    final index = refundRequests.indexWhere((request) => request.id == id);
    if (index < 0) return;
    final request = refundRequests[index];
    if (!request.canComplete) return;
    final now = _clock();
    final balanceBefore = accountBalance(request.tenantName);
    final resolvedActual = (actualAmount ?? request.amount)
        .clamp(0, request.amount)
        .toInt();
    refundRequests[index] = request.copyWith(
      status: RefundRequestStatus.completed,
      actualAmount: resolvedActual,
    );
    final releasedBalance = balanceBefore + request.amount;
    final balanceAfter = accountBalance(request.tenantName);
    _appendLedgerChange(
      tenantName: request.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.unfreeze,
      businessType: BalanceLedgerBusinessType.refund,
      balanceBefore: balanceBefore,
      balanceAfter: releasedBalance,
      applicationName: request.applicationName,
      relatedOrderId: request.id,
      channel: '原路退回',
      remark: '退款完成，解除冻结并扣减实际退款金额',
    );
    _appendLedgerChange(
      tenantName: request.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.expense,
      businessType: BalanceLedgerBusinessType.refund,
      balanceBefore: releasedBalance,
      balanceAfter: balanceAfter,
      applicationName: request.applicationName,
      relatedOrderId: request.id,
      channel: '原路退回',
      remark: '实际退款 ¥ $resolvedActual',
    );
    activityStore.record(
      icon: Icons.task_alt_outlined,
      title: '退款申请已完成',
      description: '${request.tenantName} · 实退 ¥ $resolvedActual',
      tenantName: request.tenantName,
    );
    notifyListeners();
  }

  /// 驳回退款申请并释放对应可退额度。
  void rejectRefundRequest(String id, {String? reason}) {
    final index = refundRequests.indexWhere((request) => request.id == id);
    if (index < 0) return;
    final request = refundRequests[index];
    if (!request.canReject) return;
    final now = _clock();
    final balanceBefore = accountBalance(request.tenantName);
    refundRequests[index] = request.copyWith(
      status: RefundRequestStatus.rejected,
      reviewNote: reason?.trim() ?? '',
      reviewedAt: _formatDateTime(now),
    );
    _appendLedgerChange(
      tenantName: request.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.unfreeze,
      businessType: BalanceLedgerBusinessType.refund,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(request.tenantName),
      applicationName: request.applicationName,
      relatedOrderId: request.id,
      channel: '原路退回',
      remark: '退款申请驳回，释放冻结余额',
    );
    activityStore.record(
      icon: Icons.block_outlined,
      title: '退款申请被驳回',
      description:
          '${request.tenantName} · ¥ ${request.amount}'
          '${reason == null || reason.trim().isEmpty ? '' : ' · ${reason.trim()}'}',
      tenantName: request.tenantName,
    );
    notifyListeners();
  }

  /// 审核通过待审核的开票申请，进入开票中状态。
  void approveInvoice(String id, {String? note}) {
    final index = invoiceRecords.indexWhere((record) => record.id == id);
    if (index < 0) return;
    final record = invoiceRecords[index];
    if (!record.isPending) return;
    invoiceRecords[index] = record.copyWith(
      status: InvoiceStatus.processing,
      reviewNote: note?.trim() ?? '',
      reviewedAt: _formatDateTime(_clock()),
    );
    activityStore.record(
      icon: Icons.check_circle_outline_rounded,
      title: '开票审核通过',
      description:
          '${record.tenantName} · ¥ ${record.amount} · ${record.title}',
      tenantName: record.tenantName,
    );
    notifyListeners();
  }

  /// 驳回待审核的开票申请，必须填写驳回原因。
  void rejectInvoice(String id, {required String reason}) {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(reason, 'reason', '驳回原因不能为空');
    }
    final index = invoiceRecords.indexWhere((record) => record.id == id);
    if (index < 0) return;
    final record = invoiceRecords[index];
    if (!record.isPending) return;
    final now = _clock();
    final balanceBefore = accountBalance(record.tenantName);
    invoiceRecords[index] = record.copyWith(
      status: InvoiceStatus.rejected,
      reviewNote: trimmed,
      reviewedAt: _formatDateTime(now),
    );
    _appendLedgerChange(
      tenantName: record.tenantName,
      occurredAt: now,
      direction: BalanceLedgerDirection.unfreeze,
      businessType: BalanceLedgerBusinessType.invoiceRelease,
      balanceBefore: balanceBefore,
      balanceAfter: accountBalance(record.tenantName),
      relatedOrderId: record.id,
      channel: '发票',
      remark: '开票申请驳回，释放占用额度',
    );
    activityStore.record(
      icon: Icons.block_outlined,
      title: '开票申请被驳回',
      description: '${record.tenantName} · ¥ ${record.amount} · $trimmed',
      tenantName: record.tenantName,
    );
    notifyListeners();
  }

  /// 将已通过审核的记录标记为已完成开票。
  void completeInvoice(String id) {
    final index = invoiceRecords.indexWhere((record) => record.id == id);
    if (index < 0) return;
    final record = invoiceRecords[index];
    if (!record.canComplete) return;
    invoiceRecords[index] = record.copyWith(status: InvoiceStatus.completed);
    activityStore.record(
      icon: Icons.task_alt_outlined,
      title: '发票已完成开具',
      description:
          '${record.tenantName} · ¥ ${record.amount} · ${record.title}',
      tenantName: record.tenantName,
    );
    notifyListeners();
  }

  void updatePaymentRules(PaymentRuleConfig next) {
    paymentRules = next;
    activityStore.record(
      icon: Icons.credit_card_outlined,
      title: '更新支付规则',
      description:
          '支付方式 ${next.enabledMethods.join(' / ')} · '
          '单笔限额 ¥ ${next.minRechargeAmount} - ${next.maxRechargeAmount} · '
          '收款单独配置 ${next.collectionMethodRules.values.where((rule) => !rule.useGlobalStrategy).length} 种类型 · '
          '退款${next.allowRefund ? '开启' : '关闭'} · '
          '付款 ${next.payoutMethods.join(' / ')} · '
          '全局 ${next.payoutCycle} / 最低 ¥ ${next.minPayoutAmount} / '
          '${next.autoPayout ? '自动付款' : '人工确认'} · '
          '单独配置 ${next.payoutMethodRules.values.where((rule) => !rule.useGlobalStrategy).length} 种类型',
    );
    notifyListeners();
  }

  void updateInvoiceRules(InvoiceRuleConfig next) {
    invoiceRules = next;
    activityStore.record(
      icon: Icons.rule_outlined,
      title: '更新开票策略',
      description:
          '${next.requireReview ? '开票申请需平台审核' : '开票申请自动进入开票'} · '
          '开票周期 ${next.processingDays} 个工作日',
    );
    notifyListeners();
  }

  void _seedBalanceLedger() {
    if (balanceLedgerEntries.isNotEmpty) return;

    for (final tenant in tenantNames) {
      final drafts = <_BalanceLedgerDraft>[];
      var draftOrder = 0;

      void addDraft({
        required DateTime occurredAt,
        required BalanceLedgerDirection direction,
        required BalanceLedgerBusinessType businessType,
        required int amount,
        String applicationName = '租户空间',
        String relatedOrderId = '',
        String channel = '',
        String remark = '',
      }) {
        if (amount <= 0) return;
        drafts.add(
          _BalanceLedgerDraft(
            occurredAt: occurredAt,
            order: draftOrder++,
            direction: direction,
            businessType: businessType,
            amount: amount,
            applicationName: applicationName,
            relatedOrderId: relatedOrderId,
            channel: channel,
            remark: remark,
          ),
        );
      }

      final tenantOrders = orders.where((bill) => bill.tenantName == tenant);
      final tenantInvoices = invoiceRecords.where(
        (record) => record.tenantName == tenant,
      );
      final tenantRefunds = refundRequests.where(
        (request) => request.tenantName == tenant,
      );
      final tenantAdjustments = balanceAdjustments.where(
        (record) => record.tenantName == tenant,
      );
      final knownDates = <DateTime>[
        for (final bill in tenantOrders) ?DateTime.tryParse(bill.createdAt),
        for (final bill in tenantOrders) ?DateTime.tryParse(bill.reviewedAt),
        for (final record in tenantInvoices)
          ?DateTime.tryParse(record.appliedAt),
        for (final request in tenantRefunds)
          ?DateTime.tryParse(request.appliedAt),
        for (final request in tenantRefunds)
          ?DateTime.tryParse(request.reviewedAt),
        for (final record in tenantAdjustments)
          ?DateTime.tryParse(record.adjustedAt),
      ]..sort();
      final earliest =
          knownDates.firstOrNull ?? _clock().subtract(const Duration(days: 30));
      final openingTime = earliest.subtract(const Duration(minutes: 3));
      final latest = knownDates.lastOrNull ?? _clock();
      final closingTime = latest.isAfter(_clock()) ? latest : _clock();

      final deposit = depositBalance(tenant);
      if (deposit > 0) {
        addDraft(
          occurredAt: openingTime,
          direction: BalanceLedgerDirection.income,
          businessType: BalanceLedgerBusinessType.deposit,
          amount: deposit,
          applicationName: _tosStoreApplicationName,
          channel: '账户结转',
          remark: '期初保证金余额',
        );
      }
      final salesSettlement = salesSettlementBalance(tenant);
      if (salesSettlement > 0) {
        addDraft(
          occurredAt: openingTime.add(const Duration(seconds: 1)),
          direction: BalanceLedgerDirection.income,
          businessType: BalanceLedgerBusinessType.salesSettlement,
          amount: salesSettlement,
          applicationName: _tosStoreApplicationName,
          channel: '账户结转',
          remark: '期初销售结算余额',
        );
      }
      final promotionIncome = promotionIncomeBalance(tenant);
      if (promotionIncome > 0) {
        addDraft(
          occurredAt: openingTime.add(const Duration(seconds: 2)),
          direction: BalanceLedgerDirection.income,
          businessType: BalanceLedgerBusinessType.promotionIncome,
          amount: promotionIncome,
          channel: '账户结转',
          remark: '期初推广收益余额',
        );
      }

      for (final bill in tenantOrders) {
        if (bill.kind != RechargeBillKind.recharge &&
            bill.kind != RechargeBillKind.gift) {
          continue;
        }
        if (bill.status != RechargeBillStatus.success &&
            bill.status != RechargeBillStatus.refunded) {
          continue;
        }
        final occurredAt =
            DateTime.tryParse(bill.createdAt) ??
            openingTime.add(const Duration(seconds: 3));
        addDraft(
          occurredAt: occurredAt,
          direction: BalanceLedgerDirection.income,
          businessType: bill.kind == RechargeBillKind.recharge
              ? BalanceLedgerBusinessType.recharge
              : BalanceLedgerBusinessType.gift,
          amount: bill.amount,
          applicationName: bill.applicationName,
          relatedOrderId: bill.id,
          channel: bill.method,
          remark: bill.kind == RechargeBillKind.recharge ? '充值到账' : '活动或邀请赠送',
        );
        if (bill.status == RechargeBillStatus.refunded) {
          final refundedAt =
              DateTime.tryParse(bill.reviewedAt) ??
              occurredAt.add(const Duration(seconds: 1));
          addDraft(
            occurredAt: refundedAt,
            direction: BalanceLedgerDirection.expense,
            businessType: BalanceLedgerBusinessType.refund,
            amount: bill.amount,
            applicationName: bill.applicationName,
            relatedOrderId: bill.id,
            channel: bill.method,
            remark: '充值账单退款',
          );
        }
      }

      const occupiedInvoiceStatuses = {
        InvoiceStatus.pending,
        InvoiceStatus.processing,
        InvoiceStatus.completed,
      };
      for (final record in tenantInvoices) {
        final appliedAt =
            DateTime.tryParse(record.appliedAt) ??
            openingTime.add(const Duration(seconds: 3));
        addDraft(
          occurredAt: appliedAt,
          direction: BalanceLedgerDirection.freeze,
          businessType: BalanceLedgerBusinessType.invoiceOccupation,
          amount: record.amount,
          relatedOrderId: record.id,
          channel: '发票',
          remark: '${record.mode.label} · ${record.title}',
        );
        if (!occupiedInvoiceStatuses.contains(record.status)) {
          addDraft(
            occurredAt:
                DateTime.tryParse(record.reviewedAt) ??
                appliedAt.add(const Duration(seconds: 1)),
            direction: BalanceLedgerDirection.unfreeze,
            businessType: BalanceLedgerBusinessType.invoiceRelease,
            amount: record.amount,
            relatedOrderId: record.id,
            channel: '发票',
            remark: record.isRejected ? '开票申请驳回，释放占用额度' : '开票记录作废，释放占用额度',
          );
        }
      }

      for (final request in tenantRefunds) {
        final appliedAt = DateTime.tryParse(request.appliedAt) ?? closingTime;
        addDraft(
          occurredAt: appliedAt,
          direction: BalanceLedgerDirection.freeze,
          businessType: BalanceLedgerBusinessType.refund,
          amount: request.amount,
          applicationName: request.applicationName,
          relatedOrderId: request.id,
          channel: '原路退回',
          remark: request.reason.isEmpty ? '退款申请占用余额' : request.reason,
        );
        if (request.status == RefundRequestStatus.rejected) {
          addDraft(
            occurredAt:
                DateTime.tryParse(request.reviewedAt) ??
                appliedAt.add(const Duration(seconds: 1)),
            direction: BalanceLedgerDirection.unfreeze,
            businessType: BalanceLedgerBusinessType.refund,
            amount: request.amount,
            applicationName: request.applicationName,
            relatedOrderId: request.id,
            channel: '原路退回',
            remark: '退款申请驳回，释放冻结余额',
          );
        } else if (request.status == RefundRequestStatus.completed) {
          final completedAt =
              DateTime.tryParse(request.reviewedAt) ??
              appliedAt.add(const Duration(seconds: 1));
          addDraft(
            occurredAt: completedAt,
            direction: BalanceLedgerDirection.unfreeze,
            businessType: BalanceLedgerBusinessType.refund,
            amount: request.amount,
            applicationName: request.applicationName,
            relatedOrderId: request.id,
            channel: '原路退回',
            remark: '退款完成，解除冻结',
          );
          final actualAmount = request.actualAmount;
          addDraft(
            occurredAt: completedAt.add(const Duration(milliseconds: 1)),
            direction: BalanceLedgerDirection.expense,
            businessType: BalanceLedgerBusinessType.refund,
            amount: actualAmount,
            applicationName: request.applicationName,
            relatedOrderId: request.id,
            channel: '原路退回',
            remark: '实际退款 ¥ $actualAmount',
          );
        }
      }

      for (final record in tenantAdjustments) {
        addDraft(
          occurredAt:
              DateTime.tryParse(record.adjustedAt) ??
              closingTime.add(const Duration(milliseconds: 1)),
          direction: record.increasesBalance
              ? BalanceLedgerDirection.income
              : BalanceLedgerDirection.expense,
          businessType: BalanceLedgerBusinessType.manualAdjustment,
          amount: record.amount,
          applicationName: record.applicationName,
          relatedOrderId: record.id,
          channel: '余额调整',
          remark: [
            record.referenceNo,
            record.reason,
            record.remark,
          ].where((value) => value.isNotEmpty).join(' · '),
        );
      }

      final consumed = consumedTotal(tenant);
      if (consumed > 0) {
        for (final entry in _consumptionApplicationBreakdown(tenant).entries) {
          addDraft(
            occurredAt: closingTime,
            direction: BalanceLedgerDirection.expense,
            businessType: BalanceLedgerBusinessType.consumption,
            amount: entry.value,
            applicationName: entry.key,
            channel: '余额扣费',
            remark: '累计消费扣减',
          );
        }
      }
      final balancePaid = balanceDeduction(tenant);
      if (balancePaid > 0) {
        addDraft(
          occurredAt: closingTime,
          direction: BalanceLedgerDirection.expense,
          businessType: BalanceLedgerBusinessType.balancePayment,
          amount: balancePaid,
          channel: '余额支付',
          remark: '历史支付申请余额扣减',
        );
      }

      drafts.sort((a, b) {
        final byTime = a.occurredAt.compareTo(b.occurredAt);
        if (byTime != 0) return byTime;
        return a.order.compareTo(b.order);
      });

      var runningBalance = 0;
      for (final draft in drafts) {
        final balanceBefore = runningBalance;
        final balanceAfter = runningBalance + draft.signedAmount;
        _appendLedgerChange(
          tenantName: tenant,
          occurredAt: draft.occurredAt,
          direction: draft.direction,
          businessType: draft.businessType,
          balanceBefore: balanceBefore,
          balanceAfter: balanceAfter,
          applicationName: draft.applicationName,
          relatedOrderId: draft.relatedOrderId,
          channel: draft.channel,
          remark: draft.remark,
        );
        runningBalance = balanceAfter;
      }

      final targetBalance = accountBalance(tenant);
      if (runningBalance != targetBalance) {
        final delta = targetBalance - runningBalance;
        _appendLedgerChange(
          tenantName: tenant,
          occurredAt: closingTime.add(const Duration(milliseconds: 2)),
          direction: delta >= 0
              ? BalanceLedgerDirection.income
              : BalanceLedgerDirection.expense,
          businessType: BalanceLedgerBusinessType.adjustment,
          balanceBefore: runningBalance,
          balanceAfter: targetBalance,
          channel: '系统校准',
          remark: '使期初流水余额与账户余额一致',
        );
      }
    }
  }

  void _appendLedgerChange({
    required String tenantName,
    required DateTime occurredAt,
    required BalanceLedgerDirection direction,
    required BalanceLedgerBusinessType businessType,
    required int balanceBefore,
    required int balanceAfter,
    String applicationName = '租户空间',
    String relatedOrderId = '',
    String channel = '',
    String remark = '',
  }) {
    final amount = (balanceAfter - balanceBefore).abs();
    if (amount == 0) return;
    balanceLedgerEntries.add(
      BalanceLedgerEntry(
        id: _nextBalanceLedgerId(occurredAt),
        tenantName: tenantName,
        occurredAt: _formatDateTime(occurredAt),
        direction: direction,
        businessType: businessType,
        amount: amount,
        balanceBefore: balanceBefore,
        balanceAfter: balanceAfter,
        applicationName: applicationName,
        relatedOrderId: relatedOrderId,
        channel: channel,
        remark: remark,
      ),
    );
  }

  Map<String, int> _consumptionApplicationBreakdown(String tenantName) {
    final consumed = consumedTotal(tenantName);
    final breakdown = <String, int>{};
    if (consumed <= 0) return breakdown;

    var allocated = 0;
    for (final bill in orders) {
      if (bill.tenantName != tenantName ||
          bill.kind != RechargeBillKind.subscription ||
          !bill.isSuccess ||
          bill.method == '余额支付') {
        continue;
      }
      final remaining = consumed - allocated;
      if (remaining <= 0) break;
      final amount = bill.amount <= remaining ? bill.amount : remaining;
      final application = _normalizedApplicationName(bill.applicationName);
      breakdown.update(
        application,
        (total) => total + amount,
        ifAbsent: () => amount,
      );
      allocated += amount;
    }
    if (allocated < consumed) {
      final remainder = consumed - allocated;
      breakdown.update(
        '租户空间',
        (total) => total + remainder,
        ifAbsent: () => remainder,
      );
    }
    return breakdown;
  }

  String _nextBalanceLedgerId(DateTime occurredAt) {
    _balanceLedgerSequence++;
    return 'BL${occurredAt.year}'
        '${_balanceLedgerSequence.toString().padLeft(12, '0')}';
  }

  String _formatDateTime(DateTime value) {
    String two(int number) => number.toString().padLeft(2, '0');
    return '${value.year}-${two(value.month)}-${two(value.day)} '
        '${two(value.hour)}:${two(value.minute)}:${two(value.second)}';
  }

  bool _isBillRefundEligible(RechargeBill bill) {
    if (!bill.canRefund) return false;
    final createdAt = DateTime.tryParse(bill.createdAt);
    if (createdAt == null) return false;
    final age = _clock().difference(createdAt);
    final method = bill.method.trim().toLowerCase();
    if (method == '微信' || method == '支付宝') {
      return age <= const Duration(days: 365);
    }
    if (method == 'paypal') {
      return age <= const Duration(days: 180);
    }
    return false;
  }
}

String _normalizedApplicationName(String value) {
  final normalized = value.trim();
  return normalized.isEmpty ? '租户空间' : normalized;
}

bool _isConsoleApplication(String value) {
  return value == '控制台' || value == '租户空间';
}

const _tosStoreApplicationName = 'TOS店铺';

class _BalanceLedgerDraft {
  const _BalanceLedgerDraft({
    required this.occurredAt,
    required this.order,
    required this.direction,
    required this.businessType,
    required this.amount,
    required this.applicationName,
    required this.relatedOrderId,
    required this.channel,
    required this.remark,
  });

  final DateTime occurredAt;
  final int order;
  final BalanceLedgerDirection direction;
  final BalanceLedgerBusinessType businessType;
  final int amount;
  final String applicationName;
  final String relatedOrderId;
  final String channel;
  final String remark;

  int get signedAmount => direction.increasesBalance ? amount : -amount;
}

const initialRefundRequests = <RefundRequest>[];

const initialBillingTenantNames = <String>[
  defaultBusinessTenantName,
  '蓝海贸易有限公司',
  '恒信金融服务有限公司',
];

const initialConsumedAmounts = <String, int>{
  defaultBusinessTenantName: 1500,
  '蓝海贸易有限公司': 900,
  '恒信金融服务有限公司': 4000,
};

const initialDepositBalances = <String, int>{
  defaultBusinessTenantName: 1000,
  '蓝海贸易有限公司': 500,
  '恒信金融服务有限公司': 2000,
};

const initialSalesSettlementBalances = <String, int>{
  defaultBusinessTenantName: 1800,
  '蓝海贸易有限公司': 2400,
  '恒信金融服务有限公司': 5600,
};

const initialPromotionIncomeBalances = <String, int>{
  defaultBusinessTenantName: 200,
  '蓝海贸易有限公司': 300,
  '恒信金融服务有限公司': 0,
};

const initialRechargeBills = <RechargeBill>[
  RechargeBill(
    id: '1797747247484SuZXppAwhBjZDuJ',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 50,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-20 14:14:07',
  ),
  RechargeBill(
    id: '1797490412356RRPLRvqqICOzWUg',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-17 14:53:32',
  ),
  RechargeBill(
    id: '1797304536360YPHxrmpHqtJAKRS',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 50,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-15 11:15:36',
  ),
  RechargeBill(
    id: '1796865673166hoDBDffWqBcmoV',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-10 09:21:13',
  ),
  RechargeBill(
    id: '1796377339256vEugsfMSRMbshXsn',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-04 17:42:19',
  ),
  RechargeBill(
    id: '1796199695869uXuUarYHcNTeGwx',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 200,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-02 16:21:36',
  ),
  RechargeBill(
    id: '1795872463747fTzePBXDumSLWlm',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.success,
    method: '支付宝',
    createdAt: '2026-11-28 21:27:43',
  ),
  RechargeBill(
    id: '1795872430578VrPzERFruKtowcl',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.cancelled,
    method: '微信',
    createdAt: '2026-11-28 21:27:10',
  ),
  RechargeBill(
    id: '1795686552986QJDdsjYuJYZSUFII',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-11-26 17:49:13',
  ),
  RechargeBill(
    id: '1795510955079FYHfRxoSIwejZBs',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 50,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-11-24 17:02:35',
  ),
  RechargeBill(
    id: '1795510919568KWqCWXxEkYUEudk',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 100,
    status: RechargeBillStatus.cancelled,
    method: '微信',
    createdAt: '2026-11-24 17:01:59',
  ),
  RechargeBill(
    id: '1794024182567YhRzvKqBtNcJpSd',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 945,
    status: RechargeBillStatus.success,
    method: '支付宝',
    createdAt: '2026-11-20 10:20:00',
  ),
  RechargeBill(
    id: '1793567123408MkUwXcErTyGpLa',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.recharge,
    amount: 1000,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-11-18 09:30:00',
  ),
  RechargeBill(
    id: '1796901122401GiftWelcomeQmNc',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.gift,
    amount: 100,
    status: RechargeBillStatus.success,
    method: '活动赠送',
    createdAt: '2026-12-01 10:00:00',
  ),
  RechargeBill(
    id: '1794680201120GiftInviteRwVb',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.gift,
    amount: 50,
    status: RechargeBillStatus.success,
    method: '邀请奖励',
    createdAt: '2026-11-16 09:12:00',
  ),
  RechargeBill(
    id: '1793429911005GiftCampaignHxTg',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.gift,
    amount: 100,
    status: RechargeBillStatus.cancelled,
    method: '活动赠送',
    createdAt: '2026-11-10 09:00:00',
  ),
  RechargeBill(
    id: '1797121233456BlueSeaRechargeA1',
    tenantName: '蓝海贸易有限公司',
    kind: RechargeBillKind.recharge,
    amount: 1000,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-18 16:05:22',
  ),
  RechargeBill(
    id: '1796421246789BlueSeaRechargeB2',
    tenantName: '蓝海贸易有限公司',
    kind: RechargeBillKind.recharge,
    amount: 500,
    status: RechargeBillStatus.success,
    method: '支付宝',
    createdAt: '2026-12-08 11:30:15',
  ),
  RechargeBill(
    id: '1796317890123BlueSeaRechargeC3',
    tenantName: '蓝海贸易有限公司',
    kind: RechargeBillKind.recharge,
    amount: 200,
    status: RechargeBillStatus.cancelled,
    method: '微信',
    createdAt: '2026-12-07 10:00:00',
  ),
  RechargeBill(
    id: '1796845678901HengXinRechargeA1',
    tenantName: '恒信金融服务有限公司',
    kind: RechargeBillKind.recharge,
    amount: 5000,
    status: RechargeBillStatus.success,
    method: '微信',
    createdAt: '2026-12-16 09:20:40',
  ),
  RechargeBill(
    id: '1795765432109HengXinRechargeB2',
    tenantName: '恒信金融服务有限公司',
    kind: RechargeBillKind.recharge,
    amount: 2000,
    status: RechargeBillStatus.success,
    method: '支付宝',
    createdAt: '2026-12-01 14:12:00',
  ),
  RechargeBill(
    id: '1798000000001BlueSeaReceiptReview',
    tenantName: '蓝海贸易有限公司',
    kind: RechargeBillKind.recharge,
    amount: 500,
    status: RechargeBillStatus.pending,
    method: '对公转账',
    createdAt: '2026-12-24 10:00:00',
    payerName: '蓝海贸易有限公司',
    bankSerial: 'CMB202612240081',
    remittanceTime: '2026-12-24 09:45:00',
    remark: '12月平台充值',
  ),
  RechargeBill(
    id: '1798000000002HengXinReceiptReview',
    tenantName: '恒信金融服务有限公司',
    kind: RechargeBillKind.recharge,
    amount: 1200,
    status: RechargeBillStatus.pending,
    method: '对公转账',
    createdAt: '2026-12-23 15:20:00',
    payerName: '恒信金融服务有限公司',
    bankSerial: 'CMB202612230066',
    remittanceTime: '2026-12-23 15:05:00',
    remark: '年度服务费充值',
  ),
  RechargeBill(
    id: '1797900000001SubscriptionXingYunA1',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.subscription,
    amount: 299,
    status: RechargeBillStatus.success,
    method: '订阅扣费',
    createdAt: '2026-12-22 08:00:00',
    applicationName: 'TOS广告主',
  ),
  RechargeBill(
    id: '1797880000002SubscriptionBlueSeaA1',
    tenantName: '蓝海贸易有限公司',
    kind: RechargeBillKind.subscription,
    amount: 399,
    status: RechargeBillStatus.success,
    method: '订阅扣费',
    createdAt: '2026-12-21 09:00:00',
    applicationName: 'TospinoMall',
  ),
  RechargeBill(
    id: '1797850000003SubscriptionHengXinA1',
    tenantName: '恒信金融服务有限公司',
    kind: RechargeBillKind.subscription,
    amount: 999,
    status: RechargeBillStatus.success,
    method: '订阅扣费',
    createdAt: '2026-12-17 08:30:00',
    applicationName: 'TosERP',
  ),
  RechargeBill(
    id: '1797800000001SubscriptionXingYunPayable',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.subscription,
    amount: 299,
    status: RechargeBillStatus.payable,
    method: '订阅续费',
    createdAt: '2026-12-25 09:00:00',
    applicationName: 'TOS广告主',
  ),
  RechargeBill(
    id: '1797800000002DepositXingYunPayable',
    tenantName: defaultBusinessTenantName,
    kind: RechargeBillKind.deposit,
    amount: 1000,
    status: RechargeBillStatus.payable,
    method: '银行转账',
    createdAt: '2026-12-25 08:30:00',
  ),
];

const initialSettlementOrders = <SettlementOrderRecord>[
  SettlementOrderRecord(
    id: 'SO202612220005',
    tenantName: defaultBusinessTenantName,
    applicationId: 'tos-store',
    applicationName: _tosStoreApplicationName,
    amount: 240,
    settledAt: '2026-12-22 18:20:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612210004',
    tenantName: defaultBusinessTenantName,
    applicationId: 'tos-store',
    applicationName: _tosStoreApplicationName,
    amount: 480,
    settledAt: '2026-12-21 16:45:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612200003',
    tenantName: defaultBusinessTenantName,
    applicationId: 'tos-store',
    applicationName: _tosStoreApplicationName,
    amount: 300,
    settledAt: '2026-12-20 14:10:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612190002',
    tenantName: defaultBusinessTenantName,
    applicationId: 'tos-store',
    applicationName: _tosStoreApplicationName,
    amount: 360,
    settledAt: '2026-12-19 11:30:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612180001',
    tenantName: defaultBusinessTenantName,
    applicationId: 'tos-store',
    applicationName: _tosStoreApplicationName,
    amount: 420,
    settledAt: '2026-12-18 09:15:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612240007',
    tenantName: '蓝海贸易有限公司',
    applicationId: 'tospinomall',
    applicationName: 'TospinoMall',
    amount: 700,
    settledAt: '2026-12-24 10:20:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612230008',
    tenantName: '蓝海贸易有限公司',
    applicationId: 'tospinomall',
    applicationName: 'TospinoMall',
    amount: 800,
    settledAt: '2026-12-23 15:35:00',
  ),
  SettlementOrderRecord(
    id: 'SO202612220009',
    tenantName: '蓝海贸易有限公司',
    applicationId: 'tospinomall',
    applicationName: 'TospinoMall',
    amount: 900,
    settledAt: '2026-12-22 09:40:00',
  ),
];

const initialSettlementBills = <SettlementBill>[
  SettlementBill(
    id: 'ST202612240001',
    tenantName: defaultBusinessTenantName,
    amount: 600,
    status: SettlementBillStatus.processing,
    method: '银行转账',
    cycle: 'T+1',
    createdAt: '2026-12-24 15:30:00',
    applicationName: _tosStoreApplicationName,
    applicationId: 'tos-store',
    settlementOrderIds: ['SO202612220005', 'SO202612190002'],
  ),
  SettlementBill(
    id: 'ST202612230007',
    tenantName: defaultBusinessTenantName,
    amount: 880,
    status: SettlementBillStatus.approved,
    method: '银行转账',
    cycle: 'T+1',
    createdAt: '2026-12-23 14:00:00',
    reviewedAt: '2026-12-23 18:20:00',
  ),
  SettlementBill(
    id: 'ST202612190002',
    tenantName: defaultBusinessTenantName,
    amount: 3200,
    status: SettlementBillStatus.success,
    method: '银行转账',
    cycle: 'T+1',
    createdAt: '2026-12-19 10:30:00',
  ),
  SettlementBill(
    id: 'ST202612120003',
    tenantName: defaultBusinessTenantName,
    amount: 1800,
    status: SettlementBillStatus.success,
    method: '支付宝',
    cycle: 'T+7',
    createdAt: '2026-12-12 09:15:00',
  ),
  SettlementBill(
    id: 'ST202612200004',
    tenantName: '蓝海贸易有限公司',
    amount: 2400,
    status: SettlementBillStatus.success,
    method: '银行转账',
    cycle: 'T+1',
    createdAt: '2026-12-20 11:20:00',
  ),
  SettlementBill(
    id: 'ST202612250006',
    tenantName: '蓝海贸易有限公司',
    amount: 700,
    status: SettlementBillStatus.processing,
    method: '支付宝',
    cycle: 'T+7',
    createdAt: '2026-12-25 09:10:00',
    applicationName: 'TospinoMall',
    applicationId: 'tospinomall',
    settlementOrderIds: ['SO202612240007'],
  ),
  SettlementBill(
    id: 'ST202612220008',
    tenantName: '蓝海贸易有限公司',
    amount: 520,
    status: SettlementBillStatus.approved,
    method: '支付宝',
    cycle: 'T+7',
    createdAt: '2026-12-22 11:00:00',
    reviewedAt: '2026-12-22 16:30:00',
  ),
  SettlementBill(
    id: 'ST202612180005',
    tenantName: '恒信金融服务有限公司',
    amount: 5600,
    status: SettlementBillStatus.success,
    method: '微信',
    cycle: 'T+1',
    createdAt: '2026-12-18 16:45:00',
  ),
];

const initialInvoiceRecords = <InvoiceRecord>[
  InvoiceRecord(
    id: '26332026001234567891',
    tenantName: '恒信金融服务有限公司',
    appliedAt: '2026-12-24 09:45:12',
    amount: 800,
    invoiceType: InvoiceType.special,
    title: '恒信金融服务有限公司',
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5F8Q2K9X',
    email: 'finance@hengxin.example',
    mode: InvoiceApplicationMode.consumption,
    status: InvoiceStatus.pending,
  ),
  InvoiceRecord(
    id: '26332026001234567890',
    tenantName: '蓝海贸易有限公司',
    appliedAt: '2026-12-23 10:05:00',
    amount: 200,
    invoiceType: InvoiceType.general,
    title: '蓝海贸易有限公司',
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5E7N6P4R',
    email: 'finance@lanhai.example',
    mode: InvoiceApplicationMode.recharge,
    status: InvoiceStatus.pending,
  ),
  InvoiceRecord(
    id: '26332026001234567892',
    tenantName: defaultBusinessTenantName,
    appliedAt: '2026-12-22 16:20:00',
    amount: 50,
    invoiceType: InvoiceType.general,
    title: defaultBusinessTenantName,
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5G2T7C1M',
    email: 'finance@xingyun.example',
    mode: InvoiceApplicationMode.recharge,
    status: InvoiceStatus.rejected,
    reviewNote: '发票抬头与实名认证信息不一致，请修改后重新提交。',
    reviewedAt: '2026-12-23 09:10:00',
  ),
  InvoiceRecord(
    id: '26332026001129876543',
    tenantName: '恒信金融服务有限公司',
    appliedAt: '2026-12-19 11:20:00',
    amount: 500,
    invoiceType: InvoiceType.general,
    title: '恒信金融服务有限公司',
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5F8Q2K9X',
    email: 'finance@hengxin.example',
    mode: InvoiceApplicationMode.recharge,
    status: InvoiceStatus.processing,
  ),
  InvoiceRecord(
    id: '26332026000881234567',
    tenantName: '蓝海贸易有限公司',
    appliedAt: '2026-10-12 15:30:00',
    amount: 300,
    invoiceType: InvoiceType.general,
    title: '蓝海贸易有限公司',
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5E7N6P4R',
    email: 'finance@lanhai.example',
    mode: InvoiceApplicationMode.recharge,
    status: InvoiceStatus.completed,
  ),
  InvoiceRecord(
    id: '26332026000550987654',
    tenantName: defaultBusinessTenantName,
    appliedAt: '2026-08-03 10:12:30',
    amount: 100,
    invoiceType: InvoiceType.general,
    title: defaultBusinessTenantName,
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5G2T7C1M',
    email: 'finance@xingyun.example',
    mode: InvoiceApplicationMode.consumption,
    status: InvoiceStatus.voided,
  ),
  InvoiceRecord(
    id: '26332000005095216561',
    tenantName: defaultBusinessTenantName,
    appliedAt: '2026-06-15 17:40:58',
    amount: 820,
    invoiceType: InvoiceType.special,
    title: '深圳市禾元供应链管理有限公司',
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5DR8XK2P',
    email: 'finance@heyuan.example',
    mode: InvoiceApplicationMode.recharge,
    status: InvoiceStatus.completed,
  ),
  InvoiceRecord(
    id: '26332026000441456789',
    tenantName: '恒信金融服务有限公司',
    appliedAt: '2026-05-20 09:10:00',
    amount: 1000,
    invoiceType: InvoiceType.special,
    title: '恒信金融服务有限公司',
    titleType: InvoiceTitleType.company,
    taxpayerId: '91440300MA5F8Q2K9X',
    email: 'finance@hengxin.example',
    mode: InvoiceApplicationMode.recharge,
    status: InvoiceStatus.completed,
  ),
];
