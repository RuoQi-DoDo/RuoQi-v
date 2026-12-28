import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tenant = '星云科技有限公司';
  const otherTenant = '蓝海贸易有限公司';

  BillingInvoiceStore createStore({
    ConsoleActivityStore? activityStore,
    DateTime? now,
  }) {
    return BillingInvoiceStore(
      activityStore: activityStore,
      clock: () => now ?? DateTime(2026, 12, 25, 10, 20, 30),
    );
  }

  test('账单按租户隔离，可开票金额按充值 / 消耗口径计算', () {
    final store = createStore();
    addTearDown(store.dispose);

    expect(
      store
          .billsFor(tenantName: tenant, kind: RechargeBillKind.recharge)
          .length,
      13,
    );
    expect(
      store.billsFor(tenantName: tenant, kind: RechargeBillKind.gift).length,
      3,
    );
    expect(
      store
          .billsFor(tenantName: tenant, kind: RechargeBillKind.subscription)
          .length,
      2,
    );
    expect(
      store.billsFor(tenantName: tenant, kind: RechargeBillKind.deposit).length,
      1,
    );
    expect(store.rechargeTotal(tenant), 2795);
    expect(store.giftTotal(tenant), 150);
    expect(store.depositBalance(tenant), 1000);
    expect(store.salesSettlementBalance(tenant), 1800);
    expect(store.promotionIncomeBalance(tenant), 200);
    expect(store.consumedTotal(tenant), 1500);
    expect(store.invoicedTotal(tenant), 820);
    expect(store.accountBalance(tenant), 3625);
    expect(store.availableRechargeAmount(tenant), 1975);
    expect(store.availableConsumptionAmount(tenant), 680);
    expect(store.settlementBillsFor(tenantName: tenant).length, 4);
    expect(
      store.settlementBillsFor(tenantName: tenant).first.id,
      'ST202612240001',
    );
    expect(store.settlementBillsFor(tenantName: otherTenant).length, 3);

    final otherBills = store.billsFor(tenantName: otherTenant);
    expect(otherBills, isNotEmpty);
    expect(otherBills.every((bill) => bill.tenantName == otherTenant), isTrue);
    expect(store.availableRechargeAmount(otherTenant), 1000);
  });

  test('余额流水覆盖余额构成且流水净额与当前余额一致', () {
    final store = createStore();
    addTearDown(store.dispose);

    final entries = store.balanceLedgerFor(tenantName: tenant);
    expect(entries, isNotEmpty);
    expect(
      entries.map((entry) => entry.businessType).toSet(),
      containsAll({
        BalanceLedgerBusinessType.recharge,
        BalanceLedgerBusinessType.gift,
        BalanceLedgerBusinessType.deposit,
        BalanceLedgerBusinessType.salesSettlement,
        BalanceLedgerBusinessType.promotionIncome,
        BalanceLedgerBusinessType.invoiceOccupation,
        BalanceLedgerBusinessType.consumption,
      }),
    );
    expect(
      entries.fold(0, (total, entry) => total + entry.signedAmount),
      store.accountBalance(tenant),
    );
    expect(entries.first.balanceAfter, store.accountBalance(tenant));
    expect(
      store.balanceApplicationBreakdown(
        tenant,
        BalanceLedgerBusinessType.consumption,
        expectedTotal: store.consumedTotal(tenant),
        direction: BalanceLedgerDirection.expense,
      ),
      {'TOS广告主': 299, '租户空间': 1201},
    );
    expect(
      store
          .balanceLedgerFor(
            tenantName: tenant,
            businessType: BalanceLedgerBusinessType.consumption,
          )
          .firstWhere((entry) => entry.applicationName == 'TOS广告主')
          .amount,
      299,
    );
    expect(
      store.balanceApplicationBreakdown(
        tenant,
        BalanceLedgerBusinessType.deposit,
        expectedTotal: store.depositBalance(tenant),
        direction: BalanceLedgerDirection.income,
      ),
      {'TOS店铺': 1000},
    );
    expect(
      store.balanceApplicationBreakdown(
        tenant,
        BalanceLedgerBusinessType.salesSettlement,
        expectedTotal: store.salesSettlementBalance(tenant),
        direction: BalanceLedgerDirection.income,
      ),
      {'TOS店铺': 1800},
    );

    final bill = store.submitRecharge(
      tenantName: tenant,
      amount: 100,
      method: '微信',
    );
    final latest = store.balanceLedgerFor(tenantName: tenant).first;
    expect(latest.businessType, BalanceLedgerBusinessType.recharge);
    expect(latest.direction, BalanceLedgerDirection.income);
    expect(latest.amount, 100);
    expect(latest.balanceBefore, 3625);
    expect(latest.balanceAfter, 3725);
    expect(latest.relatedOrderId, bill.id);
    expect(latest.channel, '微信');
  });

  test('余额支付逐笔写入支出流水，退款冻结和解冻保持余额一致', () {
    final store = createStore();
    addTearDown(store.dispose);
    const ids = [
      '1797800000001SubscriptionXingYunPayable',
      '1797800000002DepositXingYunPayable',
    ];

    store.payPayableBills(ids);
    final payments = store.balanceLedgerFor(
      tenantName: tenant,
      businessType: BalanceLedgerBusinessType.balancePayment,
    );
    expect(payments.length, 2);
    expect(payments.first.balanceAfter, 2326);
    expect(payments.last.balanceBefore, 3625);
    expect(payments.fold(0, (total, entry) => total + entry.amount), 1299);
    expect(
      payments.firstWhere((entry) => entry.applicationName == 'TOS广告主').amount,
      299,
    );
    expect(store.balancePaymentBreakdown(tenant), {
      'TOS广告主': 299,
      '租户空间': 1000,
    });

    final refundStore = createStore();
    addTearDown(refundStore.dispose);
    final request = refundStore.requestRefund(
      tenantName: tenant,
      reason: '项目结束',
    );
    expect(refundStore.accountBalance(tenant), 3150);
    expect(
      refundStore.balanceLedgerFor(tenantName: tenant).first.direction,
      BalanceLedgerDirection.freeze,
    );

    refundStore.approveRefundRequest(request.id);
    refundStore.completeRefundRequest(request.id, actualAmount: 400);
    expect(refundStore.accountBalance(tenant), 3225);
    final ledger = refundStore.balanceLedgerFor(tenantName: tenant);
    expect(ledger.first.businessType, BalanceLedgerBusinessType.refund);
    expect(ledger.first.direction, BalanceLedgerDirection.expense);
    expect(ledger.first.amount, 400);
    expect(ledger.first.balanceAfter, 3225);
    expect(ledger.fold(0, (total, entry) => total + entry.signedAmount), 3225);
  });

  test('余额调整生成完整调整单和余额流水，调减不能超过当前余额', () {
    final activityStore = ConsoleActivityStore(initial: const []);
    final store = createStore(activityStore: activityStore);
    addTearDown(store.dispose);
    final otherBalanceBefore = store.accountBalance(otherTenant);

    final increase = store.submitBalanceAdjustment(
      tenantName: tenant,
      direction: BalanceAdjustmentDirection.increase,
      amount: 200,
      reason: '线下补偿',
      referenceNo: 'ADJ-2026-001',
      applicationName: '交易服务',
      remark: '客服工单补偿',
    );
    expect(increase.id, startsWith('BA2026'));
    expect(increase.balanceBefore, 3625);
    expect(increase.balanceAfter, 3825);
    expect(store.accountBalance(tenant), 3825);
    expect(store.balanceAdjustmentTotal(tenant), 200);
    expect(store.accountBalance(otherTenant), otherBalanceBefore);
    expect(activityStore.entries.first.title, '余额调增');

    final adjustment = store.balanceAdjustmentsFor(tenantName: tenant).single;
    expect(adjustment.reason, '线下补偿');
    expect(adjustment.referenceNo, 'ADJ-2026-001');
    expect(adjustment.operatorName, '平台财务管理员');
    expect(adjustment.remark, '客服工单补偿');

    final increaseLedger = store.balanceLedgerFor(tenantName: tenant).first;
    expect(
      increaseLedger.businessType,
      BalanceLedgerBusinessType.manualAdjustment,
    );
    expect(increaseLedger.direction, BalanceLedgerDirection.income);
    expect(increaseLedger.amount, 200);
    expect(increaseLedger.balanceBefore, 3625);
    expect(increaseLedger.balanceAfter, 3825);
    expect(increaseLedger.relatedOrderId, increase.id);
    expect(increaseLedger.applicationName, '交易服务');
    expect(increaseLedger.channel, '余额调整');
    expect(increaseLedger.remark, contains('ADJ-2026-001'));
    expect(
      store
          .balanceLedgerFor(tenantName: tenant)
          .fold(0, (total, entry) => total + entry.signedAmount),
      3825,
    );

    final decrease = store.submitBalanceAdjustment(
      tenantName: tenant,
      direction: BalanceAdjustmentDirection.decrease,
      amount: 100,
      reason: '重复补偿冲回',
      referenceNo: 'ADJ-2026-002',
    );
    expect(decrease.balanceBefore, 3825);
    expect(decrease.balanceAfter, 3725);
    expect(store.balanceAdjustmentTotal(tenant), 100);
    expect(store.accountBalance(tenant), 3725);
    final decreaseLedger = store.balanceLedgerFor(tenantName: tenant).first;
    expect(decreaseLedger.direction, BalanceLedgerDirection.expense);
    expect(decreaseLedger.balanceBefore, 3825);
    expect(decreaseLedger.balanceAfter, 3725);
    expect(decreaseLedger.relatedOrderId, decrease.id);
    expect(activityStore.entries.first.title, '余额调减');

    expect(
      () => store.submitBalanceAdjustment(
        tenantName: tenant,
        direction: BalanceAdjustmentDirection.decrease,
        amount: 4000,
        reason: '超额调减',
        referenceNo: 'ADJ-2026-003',
      ),
      throwsStateError,
    );
    expect(
      () => store.submitBalanceAdjustment(
        tenantName: tenant,
        direction: BalanceAdjustmentDirection.increase,
        amount: 0,
        reason: '无效金额',
        referenceNo: 'ADJ-2026-004',
      ),
      throwsArgumentError,
    );
    expect(
      () => store.submitBalanceAdjustment(
        tenantName: tenant,
        direction: BalanceAdjustmentDirection.increase,
        amount: 10,
        reason: ' ',
        referenceNo: 'ADJ-2026-005',
      ),
      throwsArgumentError,
    );
    expect(
      () => store.submitBalanceAdjustment(
        tenantName: tenant,
        direction: BalanceAdjustmentDirection.increase,
        amount: 10,
        reason: '缺少审批单号',
        referenceNo: '',
      ),
      throwsArgumentError,
    );
  });

  test('提交开票申请后待审核、占用额度并写入租户动态', () {
    final activityStore = ConsoleActivityStore(initial: const []);
    final store = createStore(activityStore: activityStore);
    addTearDown(store.dispose);

    final record = store.applyInvoice(
      const InvoiceApplicationDraft(
        tenantName: tenant,
        mode: InvoiceApplicationMode.recharge,
        amount: 100,
        email: 'finance@example.com',
        titleType: InvoiceTitleType.company,
        invoiceType: InvoiceType.general,
        title: '测试企业有限公司',
        taxpayerId: '91440300MA5F8Q2K9X',
        remark: '合同编号：HT-2026-001',
      ),
    );

    expect(record.status, InvoiceStatus.pending);
    expect(record.appliedAt, '2026-12-25 10:20:30');
    expect(record.id, startsWith('26332026'));
    expect(record.remark, '合同编号：HT-2026-001');
    expect(store.availableRechargeAmount(tenant), 1875);
    expect(store.invoicesFor(tenantName: tenant).first.id, record.id);
    expect(activityStore.entries.first.tenantName, tenant);
    expect(activityStore.entries.first.title, '提交开票申请');
    expect(
      () => store.applyInvoice(
        const InvoiceApplicationDraft(
          tenantName: tenant,
          mode: InvoiceApplicationMode.recharge,
          amount: 5000,
          email: 'finance@example.com',
          titleType: InvoiceTitleType.company,
          invoiceType: InvoiceType.general,
          title: '测试企业有限公司',
          taxpayerId: '91440300MA5F8Q2K9X',
        ),
      ),
      throwsStateError,
    );
  });

  test('在线充值遵循收款策略并生成充值账单', () {
    final activityStore = ConsoleActivityStore(initial: const []);
    final store = createStore(activityStore: activityStore);
    addTearDown(store.dispose);

    expect(store.paymentRules.minRechargeAmount, 10);
    store.updatePaymentRules(
      store.paymentRules.copyWith(
        collectionMethodRules: const {
          '微信': CollectionMethodRuleConfig(
            useGlobalStrategy: false,
            minRechargeAmount: 50,
            maxRechargeAmount: 500,
          ),
          '对公转账': CollectionMethodRuleConfig(
            useGlobalStrategy: false,
            minRechargeAmount: 200,
            maxRechargeAmount: 5000,
          ),
        },
      ),
    );
    expect(
      store.paymentRules.effectiveCollectionRuleFor('微信').minRechargeAmount,
      50,
    );
    expect(
      store.paymentRules.effectiveCollectionRuleFor('支付宝').minRechargeAmount,
      store.paymentRules.minRechargeAmount,
    );
    expect(
      () => store.submitRecharge(tenantName: tenant, amount: 5, method: '微信'),
      throwsStateError,
    );
    expect(
      () => store.submitRecharge(tenantName: tenant, amount: 40, method: '微信'),
      throwsStateError,
    );
    expect(
      () =>
          store.submitRecharge(tenantName: tenant, amount: 100, method: '对公转账'),
      throwsStateError,
    );

    final bill = store.submitRecharge(
      tenantName: tenant,
      amount: 100,
      method: '微信',
    );
    expect(bill.id, startsWith('RC2026'));
    expect(bill.kind, RechargeBillKind.recharge);
    expect(bill.amount, 100);
    expect(bill.status, RechargeBillStatus.success);
    expect(store.billsFor(tenantName: tenant).first.id, bill.id);
    expect(store.rechargeTotal(tenant), 2895);
    expect(store.availableRechargeAmount(tenant), 2075);
    expect(activityStore.entries.first.title, '账户充值');
  });

  test('批量支付待付款申请后转为成功并进入付款账单', () {
    final activityStore = ConsoleActivityStore(initial: const []);
    final store = createStore(activityStore: activityStore);
    addTearDown(store.dispose);
    const ids = [
      '1797800000001SubscriptionXingYunPayable',
      '1797800000002DepositXingYunPayable',
    ];

    expect(store.payPayableBills(ids), 2);
    for (final id in ids) {
      final bill = store.orders.firstWhere((item) => item.id == id);
      expect(bill.status, RechargeBillStatus.success);
      expect(bill.reviewedAt, '2026-12-25 10:20:30');
    }
    expect(
      store.orders
          .firstWhere(
            (item) => item.id == '1797800000001SubscriptionXingYunPayable',
          )
          .applicationName,
      'TOS广告主',
    );
    expect(
      store.orders
          .firstWhere(
            (item) => item.id == '1797800000002DepositXingYunPayable',
          )
          .applicationName,
      '租户空间',
    );
    expect(activityStore.entries.first.title, '批量发起付款');
    expect(activityStore.entries.first.description, '2 笔 · 合计 ¥ 1299 · 余额支付');
    expect(store.balanceDeduction(tenant), 1299);
    expect(store.accountBalance(tenant), 2326);
    expect(() => store.payPayableBills(ids), throwsStateError);
  });

  test('对公转账提交后待确认到账，确认前不计入余额', () {
    final store = createStore();
    addTearDown(store.dispose);

    expect(
      () => store.submitBankTransfer(
        tenantName: tenant,
        amount: 200,
        payerName: '',
        bankSerial: 'CMB001',
      ),
      throwsArgumentError,
    );
    final bill = store.submitBankTransfer(
      tenantName: tenant,
      amount: 200,
      payerName: tenant,
      bankSerial: 'CMB202612250001',
      remark: '项目充值',
    );
    expect(bill.id, startsWith('BT2026'));
    expect(bill.status, RechargeBillStatus.pending);
    expect(bill.method, '对公转账');
    expect(bill.payerName, tenant);
    expect(bill.bankSerial, 'CMB202612250001');
    expect(bill.remark, '项目充值');
    expect(store.rechargeTotal(tenant), 2795);
    expect(store.accountBalance(tenant), 3625);

    store.approveRechargeBill(bill.id, note: '银行流水核对一致');
    expect(store.rechargeTotal(tenant), 2995);
    expect(store.accountBalance(tenant), 3825);
  });

  test('收款与付款审核通过、驳回并更新账单状态', () {
    final store = createStore();
    addTearDown(store.dispose);

    const approvedReceiptId = '1798000000001BlueSeaReceiptReview';
    final blueSeaBefore = store.rechargeTotal(otherTenant);
    store.approveRechargeBill(approvedReceiptId, note: '凭证清晰');
    final approvedReceipt = store.orders.firstWhere(
      (bill) => bill.id == approvedReceiptId,
    );
    expect(approvedReceipt.status, RechargeBillStatus.success);
    expect(approvedReceipt.reviewNote, '凭证清晰');
    expect(approvedReceipt.reviewedAt, '2026-12-25 10:20:30');
    expect(store.rechargeTotal(otherTenant), blueSeaBefore + 500);

    const rejectedReceiptId = '1798000000002HengXinReceiptReview';
    store.rejectRechargeBill(rejectedReceiptId, reason: '汇款凭证缺失');
    final rejectedReceipt = store.orders.firstWhere(
      (bill) => bill.id == rejectedReceiptId,
    );
    expect(rejectedReceipt.status, RechargeBillStatus.cancelled);
    expect(rejectedReceipt.reviewNote, '汇款凭证缺失');

    const approvedPayoutId = 'ST202612240001';
    store.approveSettlementBill(approvedPayoutId, note: '核对无误');
    final approvedPayout = store.settlementBills.firstWhere(
      (bill) => bill.id == approvedPayoutId,
    );
    expect(approvedPayout.status, SettlementBillStatus.approved);
    expect(approvedPayout.reviewNote, '核对无误');
    expect(
      store.batchPaySettlementBills([approvedPayoutId], paymentMethod: '微信'),
      1,
    );
    final paidPayout = store.settlementBills.firstWhere(
      (bill) => bill.id == approvedPayoutId,
    );
    expect(paidPayout.status, SettlementBillStatus.success);
    expect(paidPayout.method, '微信');
    expect(() => store.batchPaySettlementBills(const []), throwsStateError);
    expect(
      () => store.batchPaySettlementBills([approvedPayoutId]),
      throwsStateError,
    );

    const rejectedPayoutId = 'ST202612250006';
    store.rejectSettlementBill(rejectedPayoutId, reason: '收款账户异常');
    final rejectedPayout = store.settlementBills.firstWhere(
      (bill) => bill.id == rejectedPayoutId,
    );
    expect(rejectedPayout.status, SettlementBillStatus.cancelled);
    expect(rejectedPayout.reviewNote, '收款账户异常');
  });

  test('租户收款申请按付款类型策略校验并进入平台审核', () {
    final store = createStore();
    addTearDown(store.dispose);
    store.updatePaymentRules(
      store.paymentRules.copyWith(
        payoutMethods: {'微信'},
        payoutMethodRules: const {
          '微信': PayoutMethodRuleConfig(
            useGlobalStrategy: false,
            payoutCycle: 'T+7',
            minPayoutAmount: 500,
            autoPayout: true,
          ),
        },
      ),
    );

    expect(
      () => store.requestSettlement(
        tenantName: tenant,
        amount: 100,
        method: '微信',
      ),
      throwsStateError,
    );
    expect(
      () => store.requestSettlement(
        tenantName: tenant,
        amount: 600,
        method: '银行转账',
      ),
      throwsStateError,
    );
    expect(store.availableReceivableAmount(tenant, 'TOS店铺'), 1200);
    expect(
      store
          .settlementOrdersFor(
            tenantName: tenant,
            applicationName: 'TOS店铺',
          )
          .fold(0, (total, order) => total + order.amount),
      1800,
    );
    expect(
      () => store.requestSettlement(
        tenantName: tenant,
        amount: 1801,
        method: '微信',
        applicationName: 'TOS店铺',
      ),
      throwsStateError,
    );

    final bill = store.requestSettlement(
      tenantName: tenant,
      amount: 600,
      method: '微信',
      remark: '  12月服务结算  ',
      applicationName: 'TOS店铺',
    );
    expect(bill.id, startsWith('ST2026'));
    expect(bill.status, SettlementBillStatus.processing);
    expect(bill.cycle, 'T+7');
    expect(bill.remark, '12月服务结算');
    expect(bill.applicationName, 'TOS店铺');
    expect(bill.applicationId, 'tos-store');
    expect(bill.settlementOrderIds, hasLength(5));
    expect(store.availableReceivableAmount(tenant, 'TOS店铺'), 600);
    expect(store.settlementBills.first.id, bill.id);

    store.approveSettlementBill(bill.id);
    expect(
      store.settlementBills.firstWhere((item) => item.id == bill.id).status,
      SettlementBillStatus.approved,
    );
    expect(store.batchPaySettlementBills([bill.id]), 1);
    expect(
      store.settlementBills.firstWhere((item) => item.id == bill.id).status,
      SettlementBillStatus.success,
    );

    final withdrawable = store.requestSettlement(
      tenantName: tenant,
      amount: 600,
      method: '微信',
    );
    expect(
      store.cancelSettlementRequests([withdrawable.id], tenantName: tenant),
      1,
    );
    final cancelled = store.settlementBills.firstWhere(
      (item) => item.id == withdrawable.id,
    );
    expect(cancelled.status, SettlementBillStatus.cancelled);
    expect(cancelled.reviewNote, '租户撤销申请');
  });

  test('可收款金额只统计已完成结算的订单', () {
    final store = BillingInvoiceStore(
      settlementBills: const [],
      settlementOrders: const [
        SettlementOrderRecord(
          id: 'SO-COMPLETED',
          tenantName: tenant,
          applicationId: 'tos-store',
          applicationName: 'TOS店铺',
          amount: 300,
          settledAt: '2026-12-24 10:00:00',
          status: '已完成结算',
        ),
        SettlementOrderRecord(
          id: 'SO-PENDING',
          tenantName: tenant,
          applicationId: 'tos-store',
          applicationName: 'TOS店铺',
          amount: 500,
          settledAt: '2026-12-25 10:00:00',
          status: '待结算',
        ),
      ],
      activityStore: ConsoleActivityStore(initial: const []),
    );
    addTearDown(store.dispose);

    expect(
      store
          .settlementOrdersFor(
            tenantName: tenant,
            applicationName: 'TOS店铺',
          )
          .map((order) => order.id),
      ['SO-COMPLETED'],
    );
    expect(store.availableReceivableAmount(tenant, 'TOS店铺'), 300);
  });

  test('个人抬头不保存税号，企业抬头可复用租户最近保存的信息', () {
    final store = createStore();
    addTearDown(store.dispose);

    final saved = store.savedCompanyTitleRecords(tenant);
    expect(saved.map((record) => record.title), ['星云科技有限公司', '深圳市禾元供应链管理有限公司']);
    expect(saved.first.taxpayerId, '91440300MA5G2T7C1M');
    expect(store.savedCompanyTitleRecords(otherTenant).first.title, '蓝海贸易有限公司');

    final record = store.applyInvoice(
      const InvoiceApplicationDraft(
        tenantName: tenant,
        mode: InvoiceApplicationMode.recharge,
        amount: 20,
        email: 'personal@example.com',
        titleType: InvoiceTitleType.individual,
        invoiceType: InvoiceType.general,
        title: '个人',
        taxpayerId: '91440300MA5F8Q2K9X',
        remark: '  报销凭证  ',
      ),
    );

    expect(record.titleType, InvoiceTitleType.individual);
    expect(record.taxpayerId, isEmpty);
    expect(record.remark, '报销凭证');
    expect(record.status, InvoiceStatus.pending);
    expect(
      () => store.applyInvoice(
        const InvoiceApplicationDraft(
          tenantName: tenant,
          mode: InvoiceApplicationMode.recharge,
          amount: 10,
          email: 'invalid-email',
          titleType: InvoiceTitleType.company,
          invoiceType: InvoiceType.general,
          title: '测试企业有限公司',
          taxpayerId: '91440300MA5F8Q2K9X',
        ),
      ),
      throwsArgumentError,
    );
  });

  test('作废发票与退款释放额度，且不影响其他租户', () {
    final store = createStore();
    addTearDown(store.dispose);

    store.voidInvoice('26332000005095216561');
    expect(store.invoicedTotal(tenant), 0);
    expect(store.availableRechargeAmount(tenant), 2795);

    store.refundBill('1797747247484SuZXppAwhBjZDuJ');
    expect(
      store
          .billsFor(tenantName: tenant)
          .firstWhere((bill) => bill.id == '1797747247484SuZXppAwhBjZDuJ')
          .status,
      RechargeBillStatus.refunded,
    );
    expect(store.rechargeTotal(tenant), 2745);
    expect(store.availableRechargeAmount(tenant), 2745);
    expect(store.availableRechargeAmount(otherTenant), 1000);
  });

  test('退款余额按未消耗且未开票余额计算，同一账号仅允许一笔处理中申请', () {
    final activityStore = ConsoleActivityStore(initial: const []);
    final store = createStore(activityStore: activityStore);
    addTearDown(store.dispose);

    expect(store.refundableAmount(tenant), 475);
    expect(store.hasPendingRefund(tenant), isFalse);

    final request = store.requestRefund(
      tenantName: tenant,
      reason: '  项目调整，不再使用平台  ',
    );
    expect(request.id, startsWith('RF2026'));
    expect(request.amount, 475);
    expect(request.actualAmount, 0);
    expect(request.status, RefundRequestStatus.pending);
    expect(request.reason, '项目调整，不再使用平台');
    expect(store.refundableAmount(tenant), 0);
    expect(store.hasPendingRefund(tenant), isTrue);
    expect(store.refundRequestsFor(tenantName: tenant).first.id, request.id);
    expect(store.refundRequestsFor(tenantName: otherTenant), isEmpty);
    expect(activityStore.entries.first.title, '提交退款申请');
    expect(() => store.requestRefund(tenantName: tenant), throwsStateError);

    store.rejectRefundRequest(request.id, reason: '资料不完整');
    expect(store.refundableAmount(tenant), 475);
    expect(store.hasPendingRefund(tenant), isFalse);
    expect(
      store.refundRequests.firstWhere((item) => item.id == request.id).status,
      RefundRequestStatus.rejected,
    );
    expect(
      store.refundRequests
          .firstWhere((item) => item.id == request.id)
          .reviewNote,
      '资料不完整',
    );

    final second = store.requestRefund(tenantName: tenant, amount: 200);
    expect(second.amount, 200);
    expect(store.refundableAmount(tenant), 275);
    store.approveRefundRequest(second.id, note: '核对无误');
    final approved = store.refundRequests.firstWhere(
      (item) => item.id == second.id,
    );
    expect(approved.status, RefundRequestStatus.processing);
    expect(approved.reviewNote, '核对无误');
    expect(approved.reviewedAt, '2026-12-25 10:20:30');
    store.completeRefundRequest(second.id, actualAmount: 198);
    final completed = store.refundRequests.firstWhere(
      (item) => item.id == second.id,
    );
    expect(completed.status, RefundRequestStatus.completed);
    expect(completed.actualAmount, 198);
  });

  test('退款规则排除超期、对公汇款及超期 PayPal 订单', () {
    final store = BillingInvoiceStore(
      orders: const [
        RechargeBill(
          id: 'old-wechat',
          tenantName: tenant,
          kind: RechargeBillKind.recharge,
          amount: 400,
          status: RechargeBillStatus.success,
          method: '微信',
          createdAt: '2025-11-01 10:00:00',
        ),
        RechargeBill(
          id: 'old-paypal',
          tenantName: tenant,
          kind: RechargeBillKind.recharge,
          amount: 300,
          status: RechargeBillStatus.success,
          method: 'PayPal',
          createdAt: '2026-05-01 10:00:00',
        ),
        RechargeBill(
          id: 'corporate',
          tenantName: tenant,
          kind: RechargeBillKind.recharge,
          amount: 200,
          status: RechargeBillStatus.success,
          method: '对公汇款',
          createdAt: '2026-12-01 10:00:00',
        ),
        RechargeBill(
          id: 'recent-wechat',
          tenantName: tenant,
          kind: RechargeBillKind.recharge,
          amount: 100,
          status: RechargeBillStatus.success,
          method: '微信',
          createdAt: '2026-12-20 10:00:00',
        ),
      ],
      invoiceRecords: const [],
      consumedAmounts: const {tenant: 0},
      activityStore: ConsoleActivityStore(initial: const []),
      clock: () => DateTime(2026, 12, 25, 10, 20, 30),
    );
    addTearDown(store.dispose);

    expect(store.refundableBills.map((bill) => bill.id), ['recent-wechat']);
    expect(store.refundableAmount(tenant), 100);
  });

  test('开票审核通过、驳回与完成开票的流转', () {
    final store = createStore();
    addTearDown(store.dispose);

    final approved = store.applyInvoice(
      const InvoiceApplicationDraft(
        tenantName: tenant,
        mode: InvoiceApplicationMode.recharge,
        amount: 100,
        email: 'finance@example.com',
        titleType: InvoiceTitleType.company,
        invoiceType: InvoiceType.general,
        title: '测试企业有限公司',
        taxpayerId: '91440300MA5F8Q2K9X',
      ),
    );
    expect(approved.status, InvoiceStatus.pending);
    store.approveInvoice(approved.id, note: '资料齐全');
    var reviewed = store.invoiceRecords.firstWhere(
      (record) => record.id == approved.id,
    );
    expect(reviewed.status, InvoiceStatus.processing);
    expect(reviewed.reviewNote, '资料齐全');
    expect(reviewed.reviewedAt, '2026-12-25 10:20:30');

    store.completeInvoice(approved.id);
    reviewed = store.invoiceRecords.firstWhere(
      (record) => record.id == approved.id,
    );
    expect(reviewed.status, InvoiceStatus.completed);
    expect(reviewed.canDownload, isTrue);

    final rejected = store.applyInvoice(
      const InvoiceApplicationDraft(
        tenantName: tenant,
        mode: InvoiceApplicationMode.recharge,
        amount: 50,
        email: 'finance@example.com',
        titleType: InvoiceTitleType.company,
        invoiceType: InvoiceType.general,
        title: '测试企业有限公司',
        taxpayerId: '91440300MA5F8Q2K9X',
      ),
    );
    expect(rejected.status, InvoiceStatus.pending);
    expect(
      () => store.rejectInvoice(rejected.id, reason: '  '),
      throwsArgumentError,
    );
    store.rejectInvoice(rejected.id, reason: '发票抬头不一致');
    final rejectedRecord = store.invoiceRecords.firstWhere(
      (record) => record.id == rejected.id,
    );
    expect(rejectedRecord.status, InvoiceStatus.rejected);
    expect(rejectedRecord.reviewNote, '发票抬头不一致');
    expect(store.invoicedTotal(tenant), 920);
    expect(store.availableRechargeAmount(tenant), 1875);
  });

  test('开票策略限制可选类型，关闭审核后申请直接进入开票中', () {
    final store = createStore();
    addTearDown(store.dispose);

    store.updateInvoiceRules(
      store.invoiceRules.copyWith(
        requireReview: false,
        allowConsumptionMode: false,
        allowPersonalTitle: false,
        allowSpecialInvoice: false,
      ),
    );
    expect(
      () => store.applyInvoice(
        const InvoiceApplicationDraft(
          tenantName: tenant,
          mode: InvoiceApplicationMode.consumption,
          amount: 10,
          email: 'finance@example.com',
          titleType: InvoiceTitleType.company,
          invoiceType: InvoiceType.general,
          title: '测试企业有限公司',
          taxpayerId: '91440300MA5F8Q2K9X',
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => store.applyInvoice(
        const InvoiceApplicationDraft(
          tenantName: tenant,
          mode: InvoiceApplicationMode.recharge,
          amount: 10,
          email: 'finance@example.com',
          titleType: InvoiceTitleType.individual,
          invoiceType: InvoiceType.general,
          title: '张三',
          taxpayerId: '',
        ),
      ),
      throwsArgumentError,
    );
    expect(
      () => store.applyInvoice(
        const InvoiceApplicationDraft(
          tenantName: tenant,
          mode: InvoiceApplicationMode.recharge,
          amount: 10,
          email: 'finance@example.com',
          titleType: InvoiceTitleType.company,
          invoiceType: InvoiceType.special,
          title: '测试企业有限公司',
          taxpayerId: '91440300MA5F8Q2K9X',
        ),
      ),
      throwsArgumentError,
    );

    final record = store.applyInvoice(
      const InvoiceApplicationDraft(
        tenantName: tenant,
        mode: InvoiceApplicationMode.recharge,
        amount: 10,
        email: 'finance@example.com',
        titleType: InvoiceTitleType.company,
        invoiceType: InvoiceType.general,
        title: '测试企业有限公司',
        taxpayerId: '91440300MA5F8Q2K9X',
      ),
    );
    expect(record.status, InvoiceStatus.processing);
    expect(record.reviewedAt, '2026-12-25 10:20:30');
  });

  test('支付规则关闭退款后不再允许退款', () {
    final activityStore = ConsoleActivityStore(initial: const []);
    final store = createStore(activityStore: activityStore);
    addTearDown(store.dispose);
    const billId = '1797747247484SuZXppAwhBjZDuJ';

    store.updatePaymentRules(
      store.paymentRules.copyWith(allowRefund: false, enabledMethods: {'微信'}),
    );
    expect(store.paymentRules.allowRefund, isFalse);
    expect(store.paymentRules.enabledMethods, {'微信'});
    expect(store.refundableBills, isEmpty);
    expect(store.refundableAmount(tenant), 0);
    store.refundBill(billId);
    expect(
      store
          .billsFor(tenantName: tenant)
          .firstWhere((bill) => bill.id == billId)
          .status,
      RechargeBillStatus.success,
    );
    expect(activityStore.entries.first.title, '更新支付规则');

    store.updatePaymentRules(store.paymentRules.copyWith(allowRefund: true));
    expect(store.refundableBills, isNotEmpty);
    expect(store.refundableAmount(tenant), 475);
    store.refundBill(billId);
    expect(
      store
          .billsFor(tenantName: tenant)
          .firstWhere((bill) => bill.id == billId)
          .status,
      RechargeBillStatus.refunded,
    );
  });

  test('退款审核与付款策略配置生效', () {
    final store = createStore();
    addTearDown(store.dispose);
    store.updatePaymentRules(
      store.paymentRules.copyWith(
        requireRefundReview: false,
        refundProcessingDays: 7,
        payoutMethods: {'银行转账', '微信'},
        payoutCycle: '月结',
        minPayoutAmount: 500,
        autoPayout: true,
        payoutMethodRules: const {
          '微信': PayoutMethodRuleConfig(
            useGlobalStrategy: false,
            payoutCycle: 'T+7',
            minPayoutAmount: 50,
            autoPayout: false,
          ),
        },
      ),
    );

    expect(store.paymentRules.requireRefundReview, isFalse);
    expect(store.paymentRules.refundProcessingDays, 7);
    expect(store.paymentRules.payoutMethods, {'银行转账', '微信'});
    expect(store.paymentRules.payoutCycle, '月结');
    expect(store.paymentRules.minPayoutAmount, 500);
    expect(store.paymentRules.autoPayout, isTrue);
    expect(store.paymentRules.effectivePayoutRuleFor('银行转账').payoutCycle, '月结');
    expect(store.paymentRules.effectivePayoutRuleFor('微信').payoutCycle, 'T+7');
    expect(store.paymentRules.effectivePayoutRuleFor('微信').minPayoutAmount, 50);
    expect(store.paymentRules.effectivePayoutRuleFor('微信').autoPayout, isFalse);

    final request = store.requestRefund(tenantName: tenant, reason: '关闭审核');
    expect(request.status, RefundRequestStatus.processing);
    expect(store.hasPendingRefund(tenant), isTrue);
  });

  test('个人抬头不能开具增值税专用发票', () {
    final store = createStore();
    addTearDown(store.dispose);

    expect(
      () => store.applyInvoice(
        const InvoiceApplicationDraft(
          tenantName: tenant,
          mode: InvoiceApplicationMode.recharge,
          amount: 10,
          email: 'finance@example.com',
          titleType: InvoiceTitleType.individual,
          invoiceType: InvoiceType.special,
          title: '张三',
          taxpayerId: '',
        ),
      ),
      throwsArgumentError,
    );
  });
}
