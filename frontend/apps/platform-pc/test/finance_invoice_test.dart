import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/main.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/balance_adjustment_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/balance_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/balance_ledger_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/batch_payment_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/customer_card_wallet_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/invoice_review_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/invoice_records_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/invoice_rules_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/payment_rules_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/payout_bills_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/receipt_confirmation_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/recharge_bills_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/finance_module/settlement_review_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/operations_store.dart';

void main() {
  BillingInvoiceStore createBillingStore() {
    return BillingInvoiceStore(
      activityStore: ConsoleActivityStore(initial: const []),
      clock: () => DateTime(2026, 12, 25, 10, 20, 30),
    );
  }

  OperationsStore createStore(BillingInvoiceStore billingStore) {
    return OperationsStore(billingStore: billingStore);
  }

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: ruoQiTheme(),
      home: Scaffold(body: child),
    );
  }

  void useDesktopViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> selectTenant(
    WidgetTester tester,
    String key,
    String label,
  ) async {
    await tester.tap(find.byKey(ValueKey('$key-trigger')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(ValueKey('$key-search')), label);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ValueKey('$key-option-$label')));
    await tester.pumpAndSettle();
  }

  testWidgets('收款账单页默认跨租户展示并支持按客户筛选', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(RechargeBillsBody(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('收款账单'), findsOneWidget);
    expect(find.text('类型'), findsOneWidget);
    expect(find.text('充值账单'), findsWidgets);
    expect(find.text('赠送账单'), findsWidgets);
    expect(find.text('订阅账单'), findsWidgets);
    expect(
      find.byKey(const ValueKey('platform-billing-kind-recharge')),
      findsNothing,
    );
    expect(find.text('1797747247484SuZXppAwhBjZDuJ'), findsOneWidget);
    expect(find.text('1797900000001SubscriptionXingYunA1'), findsOneWidget);
    expect(find.text('1797121233456BlueSeaRechargeA1'), findsOneWidget);
    expect(find.text('1796845678901HengXinRechargeA1'), findsOneWidget);
    expect(find.text('所属租户'), findsWidgets);

    await selectTenant(tester, 'platform-billing-tenant', '蓝海贸易有限公司');
    expect(find.text('1797121233456BlueSeaRechargeA1'), findsOneWidget);
    expect(find.text('1797880000002SubscriptionBlueSeaA1'), findsOneWidget);
    expect(find.text('1797747247484SuZXppAwhBjZDuJ'), findsNothing);
    expect(find.text('1797900000001SubscriptionXingYunA1'), findsNothing);
    expect(find.text('1796845678901HengXinRechargeA1'), findsNothing);

    expect(find.byType(Dialog), findsNothing);
    expect(find.byKey(const ValueKey('platform-billing-refund')), findsNothing);
    expect(
      find.byKey(const ValueKey('platform-billing-invoice')),
      findsNothing,
    );
    expect(find.text('退款管理'), findsNothing);
    expect(find.text('发票管理'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('付款账单仅展示成功的结算付款与已完成退款', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });
    final request = billingStore.requestRefund(
      tenantName: defaultBusinessTenantName,
      reason: '项目调整',
    );
    billingStore.approveRefundRequest(request.id);
    billingStore.completeRefundRequest(request.id);

    await tester.pumpWidget(wrap(PayoutBillsBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('付款账单'), findsOneWidget);
    expect(find.text('类型'), findsOneWidget);
    expect(find.text('结算付款'), findsWidgets);
    expect(find.text('退款'), findsOneWidget);
    expect(find.text('ST202612240001'), findsNothing);
    expect(find.text('ST202612250006'), findsNothing);
    expect(find.text('ST202612190002'), findsOneWidget);
    expect(find.text('蓝海贸易有限公司'), findsWidgets);
    expect(find.text('ST202612200004'), findsOneWidget);
    expect(find.text(request.id), findsOneWidget);
    expect(find.text('原路退回'), findsOneWidget);
    expect(find.text('¥ 475'), findsOneWidget);
    expect(find.text('已退款'), findsOneWidget);
    expect(find.text('待审核'), findsNothing);
    expect(find.text('处理中'), findsNothing);
    expect(
      find.byKey(const ValueKey('platform-payout-refund-apply-open')),
      findsNothing,
    );

    await selectTenant(tester, 'platform-payout-billing-tenant', '蓝海贸易有限公司');
    expect(find.text('ST202612200004'), findsOneWidget);
    expect(find.text('ST202612190002'), findsNothing);
    expect(find.text(request.id), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('收款确认支持确认收款、退回并更新租户余额', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });
    const approvedId = '1798000000001BlueSeaReceiptReview';
    const rejectedId = '1798000000002HengXinReceiptReview';
    final blueSeaBefore = billingStore.rechargeTotal('蓝海贸易有限公司');

    await tester.pumpWidget(wrap(ReceiptConfirmationBody(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('receipt-confirmation-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('receipt-confirmation-row-$approvedId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('receipt-confirmation-row-$rejectedId')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(ValueKey('receipt-confirmation-approve-$approvedId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-optional-confirm')));
    await tester.pumpAndSettle();
    expect(
      billingStore.orders.firstWhere((bill) => bill.id == approvedId).status,
      RechargeBillStatus.success,
    );
    expect(billingStore.rechargeTotal('蓝海贸易有限公司'), blueSeaBefore + 500);

    await tester.tap(
      find.byKey(ValueKey('receipt-confirmation-reject-$rejectedId')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('audit-required-note')),
        matching: find.byType(TextField),
      ),
      '汇款凭证缺失',
    );
    await tester.tap(find.byKey(const ValueKey('audit-required-confirm')));
    await tester.pumpAndSettle();
    final rejected = billingStore.orders.firstWhere(
      (bill) => bill.id == rejectedId,
    );
    expect(rejected.status, RechargeBillStatus.cancelled);
    expect(rejected.reviewNote, '汇款凭证缺失');
    expect(tester.takeException(), isNull);
  });

  testWidgets('付款审核支持通过、驳回并同步付款账单状态', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });
    const approvedId = 'ST202612240001';
    const rejectedId = 'ST202612250006';
    final requested = billingStore.requestSettlement(
      tenantName: defaultBusinessTenantName,
      amount: 600,
      method: '银行转账',
      remark: '12月服务结算',
      applicationName: 'TOS店铺',
    );

    await tester.pumpWidget(wrap(SettlementReviewBody(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settlement-review-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settlement-review-row-$approvedId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('settlement-review-row-$rejectedId')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('settlement-review-row-${requested.id}')),
      findsOneWidget,
    );
    expect(
      find.textContaining('TOS店铺 · 编号 tos-store · 5 笔已完成结算订单'),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(ValueKey('settlement-review-approve-$approvedId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-optional-confirm')));
    await tester.pumpAndSettle();
    expect(
      billingStore.settlementBills
          .firstWhere((bill) => bill.id == approvedId)
          .status,
      SettlementBillStatus.approved,
    );

    await tester.tap(
      find.byKey(ValueKey('settlement-review-reject-$rejectedId')),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('audit-required-note')),
        matching: find.byType(TextField),
      ),
      '收款账户异常',
    );
    await tester.tap(find.byKey(const ValueKey('audit-required-confirm')));
    await tester.pumpAndSettle();
    final rejected = billingStore.settlementBills.firstWhere(
      (bill) => bill.id == rejectedId,
    );
    expect(rejected.status, SettlementBillStatus.cancelled);
    expect(rejected.reviewNote, '收款账户异常');

    await tester.tap(
      find.byKey(ValueKey('settlement-review-view-${requested.id}')),
    );
    await tester.pumpAndSettle();
    expect(find.text('TOS店铺 · 编号 tos-store'), findsOneWidget);
    expect(find.textContaining('5 笔 · SO202612220005'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('批量付款可勾选审核通过记录并指定付款方式', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });
    const firstId = 'ST202612230007';
    const secondId = 'ST202612220008';

    await tester.pumpWidget(wrap(BatchPaymentBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('批量付款'), findsWidgets);
    expect(find.byKey(const ValueKey('batch-payment-search')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('batch-payment-row-$firstId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('batch-payment-row-$secondId')),
      findsOneWidget,
    );
    final submitButton = find.descendant(
      of: find.byKey(const ValueKey('batch-payment-submit')),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(submitButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('batch-payment-select-all')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(submitButton).onPressed, isNotNull);

    await tester.tap(find.byKey(const ValueKey('batch-payment-method')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('微信').last);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('batch-payment-submit')));
    await tester.pumpAndSettle();
    expect(find.text('确认批量付款'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '确认付款'));
    await tester.pumpAndSettle();

    expect(
      billingStore
          .settlementBillsFor(tenantName: defaultBusinessTenantName)
          .firstWhere((bill) => bill.id == firstId)
          .status,
      SettlementBillStatus.success,
    );
    expect(
      billingStore
          .settlementBillsFor(tenantName: '蓝海贸易有限公司')
          .firstWhere((bill) => bill.id == secondId)
          .status,
      SettlementBillStatus.success,
    );
    expect(
      billingStore.settlementBills
          .where((bill) => bill.id == firstId || bill.id == secondId)
          .every((bill) => bill.method == '微信'),
      isTrue,
    );
    expect(
      find.byKey(const ValueKey('batch-payment-row-$firstId')),
      findsNothing,
    );

    await tester.pumpWidget(wrap(PayoutBillsBody(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('platform-payout-billing-bill-$firstId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('platform-payout-billing-bill-$secondId')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('余额页展示租户余额并支持搜索', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(BalanceBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('客户余额'), findsWidgets);
    expect(find.byKey(const ValueKey('balance-search')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('balance-row-$defaultBusinessTenantName')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('balance-amount-星云科技有限公司')))
          .data,
      '¥ 3625',
    );
    billingStore.payPayableBills(const [
      '1797800000001SubscriptionXingYunPayable',
      '1797800000002DepositXingYunPayable',
    ]);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('balance-amount-星云科技有限公司')))
          .data,
      '¥ 2326',
    );
    final breakdown = find.byKey(
      const ValueKey('balance-payment-breakdown-星云科技有限公司'),
    );
    expect(
      find.descendant(of: breakdown, matching: find.text('TOS广告主 ¥299')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: breakdown, matching: find.text('租户空间 ¥1000')),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const ValueKey('balance-search')), '蓝海');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('balance-row-蓝海贸易有限公司')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('balance-row-$defaultBusinessTenantName')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('客户余额流水跨租户展示并支持客户与搜索筛选', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(CustomerBalanceLedgerBody(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('客户余额流水'), findsWidgets);
    expect(
      find.byKey(const ValueKey('platform-balance-ledger-search')),
      findsOneWidget,
    );
    expect(find.text('所属租户'), findsWidgets);
    expect(find.text('方向'), findsOneWidget);
    expect(find.text('业务类型'), findsOneWidget);
    expect(find.text('关联单号'), findsOneWidget);
    expect(find.text('变动前余额'), findsOneWidget);
    expect(find.text('变动后余额'), findsOneWidget);
    expect(find.text('1797747247484SuZXppAwhBjZDuJ'), findsOneWidget);
    expect(find.text('1797121233456BlueSeaRechargeA1'), findsOneWidget);

    await selectTenant(tester, 'platform-balance-ledger-tenant', '蓝海贸易有限公司');
    expect(find.text('1797121233456BlueSeaRechargeA1'), findsOneWidget);
    expect(find.text('1797747247484SuZXppAwhBjZDuJ'), findsNothing);

    await tester.enterText(
      find.byKey(const ValueKey('platform-balance-ledger-search')),
      '1797121233456BlueSeaRechargeA1',
    );
    await tester.pumpAndSettle();
    expect(find.text('1797121233456BlueSeaRechargeA1'), findsWidgets);
    expect(find.text('1796421246789BlueSeaRechargeB2'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('platform-balance-ledger-direction')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('支出').last);
    await tester.pumpAndSettle();
    expect(find.text('暂无符合条件的余额流水'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('余额调整生成调整单、余额流水并同步更新租户余额', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(BalanceAdjustmentBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('余额调整'), findsWidgets);
    expect(find.text('暂无余额调整单'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('balance-adjustment-open')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('balance-adjustment-open')));
    await tester.pumpAndSettle();
    expect(find.text('发起余额调整'), findsOneWidget);
    expect(find.text('¥ 3625'), findsWidgets);

    await tester.enterText(
      find.byKey(const ValueKey('balance-adjustment-amount')),
      '200',
    );
    await tester.enterText(
      find.byKey(const ValueKey('balance-adjustment-reference')),
      'ADJ-2026-001',
    );
    await tester.enterText(
      find.byKey(const ValueKey('balance-adjustment-reason')),
      '线下补偿',
    );
    await tester.enterText(
      find.byKey(const ValueKey('balance-adjustment-remark')),
      '客服工单补偿',
    );
    await tester.pumpAndSettle();
    expect(find.text('¥ 3825'), findsOneWidget);

    final submit = find.byKey(const ValueKey('balance-adjustment-submit'));
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('确认余额调整'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '确认调整'));
    await tester.pumpAndSettle();

    final adjustment = billingStore.balanceAdjustments.single;
    expect(adjustment.tenantName, defaultBusinessTenantName);
    expect(adjustment.direction, BalanceAdjustmentDirection.increase);
    expect(adjustment.amount, 200);
    expect(adjustment.balanceBefore, 3625);
    expect(adjustment.balanceAfter, 3825);
    expect(adjustment.referenceNo, 'ADJ-2026-001');
    expect(adjustment.reason, '线下补偿');
    expect(billingStore.accountBalance(defaultBusinessTenantName), 3825);

    final ledger = billingStore
        .balanceLedgerFor(tenantName: defaultBusinessTenantName)
        .first;
    expect(ledger.businessType, BalanceLedgerBusinessType.manualAdjustment);
    expect(ledger.relatedOrderId, adjustment.id);
    expect(ledger.applicationName, '租户空间');

    expect(
      find.byKey(ValueKey('balance-adjustment-row-${adjustment.id}')),
      findsOneWidget,
    );
    expect(find.text(adjustment.id), findsOneWidget);
    expect(find.text('ADJ-2026-001'), findsOneWidget);
    expect(find.text('线下补偿'), findsOneWidget);
    expect(find.text('平台财务管理员'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('客户卡包支持跨租户筛选与管理操作', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final walletStore = CardWalletStore();
    final store = OperationsStore(
      billingStore: billingStore,
      cardWalletStore: walletStore,
    );
    addTearDown(() {
      store.dispose();
      walletStore.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(CustomerCardWalletBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('客户卡包'), findsWidgets);
    expect(find.text('所属租户'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0001')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0006')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0008')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('customer-card-wallet-search')),
      'MOMO',
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0003')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0001')),
      findsNothing,
    );
    await tester.enterText(
      find.byKey(const ValueKey('customer-card-wallet-search')),
      '',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('customer-card-wallet-tenant')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('蓝海贸易有限公司').last);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0006')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0007')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('customer-card-wallet-row-CW0001')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('customer-card-wallet-default-CW0007')),
    );
    await tester.pumpAndSettle();
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0007').isDefault,
      isTrue,
    );
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0006').isDefault,
      isFalse,
    );
    await tester.tap(
      find.byKey(const ValueKey('customer-card-wallet-toggle-CW0007')),
    );
    await tester.pumpAndSettle();
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0007').enabled,
      isFalse,
    );
    await tester.tap(
      find.byKey(const ValueKey('customer-card-wallet-remove-CW0007')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('customer-card-wallet-remove-confirm')),
    );
    await tester.pumpAndSettle();
    expect(walletStore.accounts.any((item) => item.id == 'CW0007'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('平台可为指定租户提交开票申请并进入待审核', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsBody(store: store, initialTab: InvoiceCenterTab.apply),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('platform-invoice-tab-apply')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-tab-records')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-apply-back')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('platform-invoice-available-amount')),
          )
          .data,
      '¥ 1975',
    );
    await selectTenant(tester, 'platform-invoice-tenant', '蓝海贸易有限公司');
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('platform-invoice-available-amount')),
          )
          .data,
      '¥ 1000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('platform-invoice-amount')),
      '200',
    );
    await tester.enterText(
      find.byKey(const ValueKey('platform-invoice-email')),
      'finance@lanhai.example',
    );
    await tester.enterText(
      find.byKey(const ValueKey('platform-invoice-title')),
      '蓝海贸易有限公司',
    );
    await tester.enterText(
      find.byKey(const ValueKey('platform-invoice-taxpayer')),
      '91440300MA5E7N6P4R',
    );
    await tester.enterText(
      find.byKey(const ValueKey('platform-invoice-remark')),
      '合同编号：LH-2026-018',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('platform-invoice-submit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('platform-invoice-submit')));
    await tester.pumpAndSettle();

    final created = billingStore.invoicesFor(tenantName: '蓝海贸易有限公司').first;
    expect(created.tenantName, '蓝海贸易有限公司');
    expect(created.amount, 200);
    expect(created.status, InvoiceStatus.pending);
    expect(created.remark, '合同编号：LH-2026-018');
    expect(find.text('蓝海贸易有限公司'), findsWidgets);
    expect(find.byKey(const ValueKey('platform-invoice-submit')), findsNothing);
    expect(
      find.byKey(const ValueKey('platform-invoice-apply-open')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('platform-invoice-record-${created.id}')),
      findsOneWidget,
    );
    expect(find.textContaining('开票申请已提交'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('付款账单不再展示申请退款按钮，旧退款子视图仍可提交申请', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(PayoutBillsBody(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('platform-payout-refund-apply-open')),
      findsNothing,
    );

    await tester.pumpWidget(
      wrap(PayoutBillsBody(store: store, initialApply: true)),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('platform-payout-refund-apply-back')),
      findsOneWidget,
    );
    await selectTenant(tester, 'platform-refund-tenant', '蓝海贸易有限公司');

    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('platform-refund-available-amount')),
          )
          .data,
      '¥ 100',
    );
    await tester.enterText(
      find.byKey(const ValueKey('platform-refund-reason')),
      '客户申请停止服务',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('platform-refund-submit')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('platform-refund-submit')));
    await tester.pumpAndSettle();

    final request = billingStore.refundRequests.single;
    expect(request.tenantName, '蓝海贸易有限公司');
    expect(request.amount, 100);
    expect(request.reason, '客户申请停止服务');
    expect(request.status, RefundRequestStatus.pending);
    expect(
      find.byKey(ValueKey('platform-payout-billing-bill-${request.id}')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('付款审核支持处理退款通过、完成与驳回', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });
    final approved = billingStore.requestRefund(
      tenantName: defaultBusinessTenantName,
      reason: '项目停止使用',
    );
    final rejected = billingStore.requestRefund(
      tenantName: '蓝海贸易有限公司',
      reason: '客户申请退款',
    );

    await tester.pumpWidget(wrap(SettlementReviewBody(store: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('settlement-review-search')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('settlement-review-row-${approved.id}')),
      findsOneWidget,
    );
    expect(
      find.byKey(ValueKey('settlement-review-row-${rejected.id}')),
      findsOneWidget,
    );

    final approveButton = find.byKey(
      ValueKey('settlement-review-approve-${approved.id}'),
    );
    await tester.ensureVisible(approveButton);
    await tester.pumpAndSettle();
    await tester.tap(approveButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-optional-confirm')));
    await tester.pumpAndSettle();
    expect(
      billingStore.refundRequests
          .firstWhere((item) => item.id == approved.id)
          .status,
      RefundRequestStatus.processing,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '处理中'));
    await tester.pumpAndSettle();
    final completeButton = find.byKey(
      ValueKey('settlement-review-complete-${approved.id}'),
    );
    await tester.ensureVisible(completeButton);
    await tester.pumpAndSettle();
    await tester.tap(completeButton);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, '完成退款'),
      ),
    );
    await tester.pumpAndSettle();
    final completed = billingStore.refundRequests.firstWhere(
      (item) => item.id == approved.id,
    );
    expect(completed.status, RefundRequestStatus.completed);
    expect(completed.actualAmount, completed.amount);

    await tester.tap(find.widgetWithText(ChoiceChip, '待处理'));
    await tester.pumpAndSettle();
    final rejectButton = find.byKey(
      ValueKey('settlement-review-reject-${rejected.id}'),
    );
    await tester.ensureVisible(rejectButton);
    await tester.pumpAndSettle();
    await tester.tap(rejectButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-required-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('请填写原因/说明'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('audit-required-note')),
        matching: find.byType(TextField),
      ),
      '退款金额核对不一致',
    );
    await tester.tap(find.byKey(const ValueKey('audit-required-confirm')));
    await tester.pumpAndSettle();
    final rejectedRecord = billingStore.refundRequests.firstWhere(
      (item) => item.id == rejected.id,
    );
    expect(rejectedRecord.status, RefundRequestStatus.rejected);
    expect(rejectedRecord.reviewNote, '退款金额核对不一致');

    await tester.tap(find.widgetWithText(ChoiceChip, '已关闭'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(ValueKey('settlement-review-row-${rejected.id}')),
      findsOneWidget,
    );
    expect(find.textContaining('退款金额核对不一致'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('开票审核详情展示申请备注信息', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });
    final created = billingStore.applyInvoice(
      const InvoiceApplicationDraft(
        tenantName: defaultBusinessTenantName,
        mode: InvoiceApplicationMode.recharge,
        amount: 20,
        email: 'finance@xingyun.example',
        titleType: InvoiceTitleType.company,
        invoiceType: InvoiceType.general,
        title: '星云科技有限公司',
        taxpayerId: '91440300MA5G2T7C1M',
        remark: '合同编号：A-2026-009',
      ),
    );

    await tester.pumpWidget(wrap(InvoiceReviewBody(store: store)));
    await tester.pumpAndSettle();

    final view = find.byKey(ValueKey('invoice-review-view-${created.id}'));
    await tester.ensureVisible(view);
    await tester.pumpAndSettle();
    await tester.tap(view);
    await tester.pumpAndSettle();

    expect(find.text('备注信息：'), findsOneWidget);
    expect(find.text('合同编号：A-2026-009'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('平台开票记录默认展示全部租户并支持作废', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(InvoiceRecordsBody(store: store)));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('platform-invoice-submit')), findsNothing);
    expect(
      find.byKey(const ValueKey('platform-invoice-tab-apply')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-tab-records')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-apply-open')),
      findsOneWidget,
    );
    expect(find.text('26332000005095216561'), findsOneWidget);
    expect(find.text('26332026000881234567'), findsOneWidget);
    expect(find.text('26332026001129876543'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('platform-invoice-apply-open')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('platform-invoice-apply-back')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-submit')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('platform-invoice-apply-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('platform-invoice-submit')), findsNothing);
    expect(
      find.byKey(const ValueKey('platform-invoice-apply-open')),
      findsOneWidget,
    );

    const invoiceId = '26332026000881234567';
    await tester.tap(
      find.byKey(const ValueKey('platform-invoice-void-$invoiceId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('platform-invoice-confirm-void')),
    );
    await tester.pumpAndSettle();

    expect(
      billingStore.invoiceRecords
          .firstWhere((record) => record.id == invoiceId)
          .status,
      InvoiceStatus.voided,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('开票审核支持通过、完成开票与驳回并同步状态', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(InvoiceReviewBody(store: store)));
    await tester.pumpAndSettle();

    const approvedId = '26332026001234567890';
    final approveButton = find.byKey(
      const ValueKey('invoice-review-approve-$approvedId'),
    );
    expect(approveButton, findsOneWidget);
    await tester.tap(approveButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-optional-confirm')));
    await tester.pumpAndSettle();

    expect(
      billingStore.invoiceRecords
          .firstWhere((record) => record.id == approvedId)
          .status,
      InvoiceStatus.processing,
    );
    expect(
      find.byKey(const ValueKey('invoice-review-row-$approvedId')),
      findsNothing,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '开票中'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('invoice-review-row-$approvedId')),
      findsOneWidget,
    );

    const processingId = '26332026001129876543';
    await tester.ensureVisible(
      find.byKey(const ValueKey('invoice-review-complete-$processingId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('invoice-review-complete-$processingId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, '完成开票'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      billingStore.invoiceRecords
          .firstWhere((record) => record.id == processingId)
          .status,
      InvoiceStatus.completed,
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '待审核'));
    await tester.pumpAndSettle();
    const rejectedId = '26332026001234567891';
    await tester.ensureVisible(
      find.byKey(const ValueKey('invoice-review-reject-$rejectedId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('invoice-review-reject-$rejectedId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-required-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('请填写原因/说明'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('audit-required-note')),
        matching: find.byType(TextField),
      ),
      '发票抬头信息不一致',
    );
    await tester.tap(find.byKey(const ValueKey('audit-required-confirm')));
    await tester.pumpAndSettle();
    final rejected = billingStore.invoiceRecords.firstWhere(
      (record) => record.id == rejectedId,
    );
    expect(rejected.status, InvoiceStatus.rejected);
    expect(rejected.reviewNote, '发票抬头信息不一致');

    await tester.tap(find.widgetWithText(ChoiceChip, '已驳回'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('invoice-review-row-$rejectedId')),
      findsOneWidget,
    );
    expect(find.textContaining('发票抬头信息不一致'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('付款策略中的退款设置可关闭退款并约束退款申请', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(PayoutRulesBody(store: store)));
    await tester.pumpAndSettle();
    expect(billingStore.paymentRules.allowRefund, isTrue);

    final refundSwitch = find.byKey(const ValueKey('payment-rule-refund'));
    await tester.ensureVisible(refundSwitch);
    await tester.pumpAndSettle();
    await tester.tap(refundSwitch);
    await tester.pumpAndSettle();
    final save = find.byKey(const ValueKey('payment-rules-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(billingStore.paymentRules.allowRefund, isFalse);
    expect(find.text('付款策略已保存'), findsOneWidget);

    await tester.pumpWidget(wrap(RechargeBillsBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('platform-billing-refund')), findsNothing);
    expect(
      find.byKey(const ValueKey('platform-billing-invoice')),
      findsNothing,
    );

    await tester.pumpWidget(
      wrap(PayoutBillsBody(store: store, initialApply: true)),
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('platform-refund-submit')),
          )
          .onPressed,
      isNull,
    );
    expect(find.text('当前支付规则未开启退款'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('收款策略与付款策略统一保存收款、退款和付款配置', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(CollectionRulesBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('收款策略'), findsWidgets);
    expect(find.text('全局策略'), findsOneWidget);
    expect(find.text('收款类型策略'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('payment-rule-method-微信')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('payment-rule-min')), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-rule-max')), findsOneWidget);

    final customWechat = find.byKey(
      const ValueKey('payment-rule-collection-custom-微信'),
    );
    await tester.ensureVisible(customWechat);
    await tester.pumpAndSettle();
    await tester.tap(customWechat);
    await tester.pumpAndSettle();

    final wechatMin = find.byKey(
      const ValueKey('payment-rule-collection-微信-min'),
    );
    await tester.ensureVisible(wechatMin);
    await tester.pumpAndSettle();
    await tester.tap(wechatMin);
    await tester.pumpAndSettle();
    await tester.tap(find.text('¥ 50').last);
    await tester.pumpAndSettle();

    final wechatMax = find.byKey(
      const ValueKey('payment-rule-collection-微信-max'),
    );
    await tester.ensureVisible(wechatMax);
    await tester.pumpAndSettle();
    await tester.tap(wechatMax);
    await tester.pumpAndSettle();
    await tester.tap(find.text('¥ 5000').last);
    await tester.pumpAndSettle();

    final alipaySwitch = find.byKey(const ValueKey('payment-rule-method-支付宝'));
    await tester.ensureVisible(alipaySwitch);
    await tester.pumpAndSettle();
    await tester.tap(alipaySwitch);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('payment-rules-save')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('payment-rules-save')));
    await tester.pumpAndSettle();
    expect(billingStore.paymentRules.enabledMethods, {'微信', '对公转账'});
    final wechatCollectionRule =
        billingStore.paymentRules.collectionMethodRules['微信']!;
    expect(wechatCollectionRule.useGlobalStrategy, isFalse);
    expect(wechatCollectionRule.minRechargeAmount, 50);
    expect(wechatCollectionRule.maxRechargeAmount, 5000);
    expect(
      billingStore.paymentRules
          .effectiveCollectionRuleFor('对公转账')
          .minRechargeAmount,
      billingStore.paymentRules.minRechargeAmount,
    );
    expect(find.text('收款策略已保存'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(wrap(PayoutRulesBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('付款策略'), findsWidgets);
    expect(find.text('全局策略'), findsOneWidget);
    expect(find.text('付款类型策略'), findsOneWidget);
    expect(find.text('退款'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('payment-rule-refund-review')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-rule-refund-days')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-rule-payout-method-银行转账')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-rule-payout-cycle')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-rule-payout-min')),
      findsOneWidget,
    );
    final refundReview = find.byKey(
      const ValueKey('payment-rule-refund-review'),
    );
    await tester.ensureVisible(refundReview);
    await tester.pumpAndSettle();
    await tester.tap(refundReview);
    await tester.pumpAndSettle();

    final payoutAlipaySwitch = find.byKey(
      const ValueKey('payment-rule-payout-method-支付宝'),
    );
    await tester.ensureVisible(payoutAlipaySwitch);
    await tester.pumpAndSettle();
    await tester.tap(payoutAlipaySwitch);
    await tester.pumpAndSettle();

    final payoutCustomWechat = find.byKey(
      const ValueKey('payment-rule-payout-custom-微信'),
    );
    await tester.ensureVisible(payoutCustomWechat);
    await tester.pumpAndSettle();
    await tester.tap(payoutCustomWechat);
    await tester.pumpAndSettle();

    final payoutWechatCycle = find.byKey(
      const ValueKey('payment-rule-payout-微信-cycle'),
    );
    await tester.ensureVisible(payoutWechatCycle);
    await tester.pumpAndSettle();
    await tester.tap(payoutWechatCycle);
    await tester.pumpAndSettle();
    await tester.tap(find.text('T+7').last);
    await tester.pumpAndSettle();

    final payoutWechatMin = find.byKey(
      const ValueKey('payment-rule-payout-微信-min'),
    );
    await tester.ensureVisible(payoutWechatMin);
    await tester.pumpAndSettle();
    await tester.tap(payoutWechatMin);
    await tester.pumpAndSettle();
    await tester.tap(find.text('¥ 500').last);
    await tester.pumpAndSettle();

    final payoutWechatAuto = find.byKey(
      const ValueKey('payment-rule-payout-微信-auto'),
    );
    await tester.ensureVisible(payoutWechatAuto);
    await tester.pumpAndSettle();
    await tester.tap(payoutWechatAuto);
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('payment-rules-save')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('payment-rules-save')));
    await tester.pumpAndSettle();
    expect(billingStore.paymentRules.requireRefundReview, isFalse);
    expect(billingStore.paymentRules.payoutMethods, {'银行转账', '微信'});
    final wechatRule = billingStore.paymentRules.payoutMethodRules['微信']!;
    expect(wechatRule.useGlobalStrategy, isFalse);
    expect(wechatRule.payoutCycle, 'T+7');
    expect(wechatRule.minPayoutAmount, 500);
    expect(wechatRule.autoPayout, isTrue);
    expect(
      billingStore.paymentRules.effectivePayoutRuleFor('银行转账').payoutCycle,
      billingStore.paymentRules.payoutCycle,
    );
    expect(
      billingStore.paymentRules.effectivePayoutRuleFor('微信').payoutCycle,
      'T+7',
    );
    expect(find.text('付款策略已保存'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('开票策略保存后隐藏租户申请页的受限选项', (tester) async {
    useDesktopViewport(tester);
    final billingStore = createBillingStore();
    final store = createStore(billingStore);
    addTearDown(() {
      store.dispose();
      billingStore.dispose();
    });

    await tester.pumpWidget(wrap(InvoiceRulesBody(store: store)));
    await tester.pumpAndSettle();
    for (final key in const [
      'invoice-rule-review',
      'invoice-rule-special',
      'invoice-rule-personal',
      'invoice-rule-consumption',
    ]) {
      final toggle = find.byKey(ValueKey(key));
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
    }
    final save = find.byKey(const ValueKey('invoice-rules-save'));
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();

    expect(billingStore.invoiceRules.requireReview, isFalse);
    expect(billingStore.invoiceRules.allowSpecialInvoice, isFalse);
    expect(billingStore.invoiceRules.allowPersonalTitle, isFalse);
    expect(billingStore.invoiceRules.allowConsumptionMode, isFalse);
    expect(find.text('开票策略已保存'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsBody(store: store, initialTab: InvoiceCenterTab.apply),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('platform-invoice-mode-consumption')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-title-individual')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('platform-invoice-type-special')),
      findsNothing,
    );
    expect(find.textContaining('开票申请提交后需经商业运营审核'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('财务页面可通过商业运营深链接打开', (tester) async {
    useDesktopViewport(tester);
    for (final (location, marker) in const [
      (
        '/platform/tenant/recharge-billing',
        'platform-billing-bill-1797747247484SuZXppAwhBjZDuJ',
      ),
      ('/platform/tenant/receipt-confirmation', 'receipt-confirmation-search'),
      ('/platform/tenant/receipt-review', 'receipt-confirmation-search'),
      (
        '/platform/tenant/payout-billing',
        'platform-payout-billing-bill-ST202612190002',
      ),
      ('/platform/tenant/payout-review', 'settlement-review-search'),
      ('/platform/tenant/batch-payment', 'batch-payment-search'),
      (
        '/platform/tenant/refund-billing',
        'platform-payout-billing-bill-ST202612190002',
      ),
      ('/platform/tenant/refund-management', 'platform-refund-submit'),
      ('/platform/tenant/refund-review', 'settlement-review-search'),
      ('/platform/tenant/balance', 'balance-search'),
      ('/platform/tenant/balance-ledger', 'platform-balance-ledger-search'),
      ('/platform/tenant/balance-adjustment', 'balance-adjustment-open'),
      ('/platform/tenant/customer-card-wallet', 'customer-card-wallet-search'),
      ('/platform/tenant/invoice-apply', 'platform-invoice-submit'),
      ('/platform/tenant/invoice-review', 'invoice-review-search'),
      (
        '/platform/tenant/invoice-records',
        'platform-invoice-record-26332000005095216561',
      ),
      ('/platform/tenant/collection-rules', 'payment-rule-method-微信'),
      ('/platform/tenant/refund-rules', 'payment-rule-refund'),
      ('/platform/tenant/payout-rules', 'payment-rule-payout-method-银行转账'),
      ('/platform/tenant/payment-rules', 'payment-rule-method-微信'),
      ('/platform/tenant/invoice-rules', 'invoice-rule-review'),
    ]) {
      await tester.pumpWidget(
        PlatformApp(key: ValueKey(location), initialLocation: location),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(marker)), findsOneWidget);
      expect(find.text('财务管理'), findsOneWidget);
      expect(find.text('发票管理'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
