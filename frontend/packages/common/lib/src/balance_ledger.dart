/// 余额流水方向。
enum BalanceLedgerDirection {
  income('收入'),
  expense('支出'),
  freeze('冻结'),
  unfreeze('解冻');

  const BalanceLedgerDirection(this.label);

  final String label;

  bool get increasesBalance =>
      this == BalanceLedgerDirection.income ||
      this == BalanceLedgerDirection.unfreeze;
}

/// 会导致账户余额增加、减少或占用变化的业务类型。
enum BalanceLedgerBusinessType {
  opening('期初结转'),
  recharge('充值'),
  gift('赠送'),
  deposit('保证金'),
  salesSettlement('销售结算'),
  promotionIncome('推广收益'),
  consumption('消费'),
  invoiceOccupation('开票占用'),
  invoiceRelease('开票释放'),
  balancePayment('余额支付'),
  refund('退款'),
  manualAdjustment('余额调整'),
  adjustment('余额校准');

  const BalanceLedgerBusinessType(this.label);

  final String label;

  bool get isIncomeCategory =>
      this == BalanceLedgerBusinessType.opening ||
      this == BalanceLedgerBusinessType.recharge ||
      this == BalanceLedgerBusinessType.gift ||
      this == BalanceLedgerBusinessType.deposit ||
      this == BalanceLedgerBusinessType.salesSettlement ||
      this == BalanceLedgerBusinessType.promotionIncome;
}

/// 商业运营余额调整方向。
enum BalanceAdjustmentDirection {
  increase('调增'),
  decrease('调减');

  const BalanceAdjustmentDirection(this.label);

  final String label;

  bool get increasesBalance => this == BalanceAdjustmentDirection.increase;
}

/// 一条商业运营发起的余额调整单。
///
/// 调整单是余额调整页面的正式账单记录，并与 [BalanceLedgerEntry] 通过
/// [id] 关联，确保余额变动、调整依据和流水能够相互追溯。
class BalanceAdjustmentRecord {
  const BalanceAdjustmentRecord({
    required this.id,
    required this.tenantName,
    required this.adjustedAt,
    required this.direction,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    required this.applicationName,
    required this.reason,
    required this.referenceNo,
    required this.operatorName,
    this.remark = '',
  });

  final String id;
  final String tenantName;
  final String adjustedAt;
  final BalanceAdjustmentDirection direction;
  final int amount;
  final int balanceBefore;
  final int balanceAfter;
  final String applicationName;
  final String reason;
  final String referenceNo;
  final String operatorName;
  final String remark;

  bool get increasesBalance => direction.increasesBalance;

  int get signedAmount => increasesBalance ? amount : -amount;
}

/// 一条账户余额流水。
///
/// [amount] 始终保存正数，资金方向由 [direction] 决定：
/// 收入 / 解冻增加可用余额，支出 / 冻结减少可用余额。
class BalanceLedgerEntry {
  const BalanceLedgerEntry({
    required this.id,
    required this.tenantName,
    required this.occurredAt,
    required this.direction,
    required this.businessType,
    required this.amount,
    required this.balanceBefore,
    required this.balanceAfter,
    this.applicationName = '租户空间',
    this.relatedOrderId = '',
    this.channel = '',
    this.remark = '',
  });

  final String id;
  final String tenantName;
  final String occurredAt;
  final BalanceLedgerDirection direction;
  final BalanceLedgerBusinessType businessType;
  final int amount;
  final int balanceBefore;
  final int balanceAfter;
  final String applicationName;
  final String relatedOrderId;
  final String channel;
  final String remark;

  bool get increasesBalance => direction.increasesBalance;

  int get signedAmount => increasesBalance ? amount : -amount;
}
