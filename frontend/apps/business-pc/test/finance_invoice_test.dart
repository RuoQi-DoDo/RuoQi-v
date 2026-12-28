import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/console/finance/balance_ledger_page.dart';
import 'package:ruoqi_business_pc/console/finance/card_wallet_page.dart';
import 'package:ruoqi_business_pc/console/finance/invoice_records_page.dart';
import 'package:ruoqi_business_pc/console/finance/my_balance_page.dart';
import 'package:ruoqi_business_pc/console/finance/recharge_page.dart';
import 'package:ruoqi_business_pc/console/finance/recharge_bills_page.dart';
import 'package:ruoqi_business_pc/console/finance/receipt_bills_page.dart';
import 'package:ruoqi_business_pc/console/finance/receipt_apply_page.dart';
import 'package:ruoqi_business_pc/main.dart';

void main() {
  BillingInvoiceStore createStore() {
    return BillingInvoiceStore(
      activityStore: ConsoleActivityStore(initial: const []),
      clock: () => DateTime(2026, 12, 25, 10, 20, 30),
    );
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

  testWidgets('支付账单在同一表格展示充值、赠送与订阅类型', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(RechargeBillsPage(billingStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('支付账单'), findsOneWidget);
    expect(find.text('类型'), findsOneWidget);
    expect(find.text('付款编号'), findsOneWidget);
    expect(find.text('应用'), findsOneWidget);
    expect(find.text('租户空间'), findsWidgets);
    expect(find.text('充值账单'), findsWidgets);
    expect(find.text('赠送账单'), findsWidgets);
    expect(find.text('订阅账单'), findsWidgets);
    expect(find.text('1797747247484SuZXppAwhBjZDuJ'), findsOneWidget);
    expect(find.text('1796901122401GiftWelcomeQmNc'), findsOneWidget);
    expect(find.text('1797900000001SubscriptionXingYunA1'), findsOneWidget);
    expect(find.text('1797800000001SubscriptionXingYunPayable'), findsNothing);
    expect(find.text('1797800000002DepositXingYunPayable'), findsNothing);
    expect(find.text('1795872430578VrPzERFruKtowcl'), findsNothing);
    expect(find.byKey(const ValueKey('billing-kind-recharge')), findsNothing);
    expect(find.byKey(const ValueKey('billing-kind-gift')), findsNothing);
    expect(find.text('成功'), findsWidgets);
    expect(find.text('已取消'), findsNothing);
    expect(find.text('待付款'), findsNothing);
    expect(find.text('退款管理'), findsNothing);
    expect(find.text('发票管理'), findsNothing);
    expect(find.byKey(const ValueKey('billing-refund')), findsNothing);
    expect(find.byKey(const ValueKey('billing-invoice')), findsNothing);
    expect(find.text('导出'), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('我的余额展示当前租户余额构成并实时更新', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(MyBalancePage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(find.text('我的余额'), findsOneWidget);
    expect(find.text('项目'), findsOneWidget);
    expect(find.text('所属应用'), findsOneWidget);
    expect(find.text('控制台'), findsWidgets);
    expect(find.text('不属于任何应用'), findsWidgets);
    expect(find.text('TOS广告主'), findsNothing);
    expect(find.text('TOS店铺'), findsNWidgets(2));
    expect(find.text('编号 tos-store'), findsNWidgets(2));
    expect(find.text('订阅应用'), findsNWidgets(2));
    expect(find.text('已消耗金额'), findsNothing);
    expect(find.text('按订阅应用拆分'), findsNothing);
    expect(find.text('租户空间'), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('my-balance-amount'))).data,
      '¥ 3625',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('my-balance-recharge')))
          .data,
      '¥ 2795',
    );
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('my-balance-gift'))).data,
      '¥ 150',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('my-balance-detail-deposit')))
          .data,
      '¥ 1000',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('my-balance-detail-sales')))
          .data,
      '¥ 1800',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-promotion')),
          )
          .data,
      '¥ 200',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-adjustment')),
          )
          .data,
      '¥ 0',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-invoiced')),
          )
          .data,
      '¥ 820',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('my-balance-refundable')))
          .data,
      '¥ 475',
    );

    store.submitRecharge(
      tenantName: defaultBusinessTenantName,
      amount: 100,
      method: '微信',
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('my-balance-amount'))).data,
      '¥ 3725',
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('my-balance-recharge')))
          .data,
      '¥ 2895',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('余额支付扣减在余额构成中对应到订阅应用', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    store.payPayableBills(const [
      '1797800000001SubscriptionXingYunPayable',
      '1797800000002DepositXingYunPayable',
    ]);
    expect(store.balancePaymentBreakdown(defaultBusinessTenantName), {
      'TOS广告主': 299,
      '租户空间': 1000,
    });

    await tester.pumpWidget(wrap(MyBalancePage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-balance-paid')),
          )
          .data,
      '- ¥ 1299',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-balance-paid-TOS广告主')),
          )
          .data,
      '- ¥ 299',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-balance-paid-租户空间')),
          )
          .data,
      '- ¥ 1000',
    );
    expect(find.text('租户空间'), findsNothing);
    expect(find.text('控制台'), findsWidgets);
    expect(find.text('编号 tos-advertiser'), findsOneWidget);

    await tester.pumpWidget(wrap(BalanceLedgerPage(billingStore: store)));
    await tester.pumpAndSettle();
    final subscriptionEntry = store
        .balanceLedgerFor(
          tenantName: defaultBusinessTenantName,
          businessType: BalanceLedgerBusinessType.balancePayment,
        )
        .firstWhere((entry) => entry.applicationName == 'TOS广告主');
    expect(
      subscriptionEntry.relatedOrderId,
      '1797800000001SubscriptionXingYunPayable',
    );
    final subscriptionEntryRow = find.byKey(
      ValueKey('business-balance-ledger-entry-${subscriptionEntry.id}'),
    );
    expect(subscriptionEntryRow, findsOneWidget);
    expect(
      find.descendant(
        of: subscriptionEntryRow,
        matching: find.text('TOS广告主'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('平台余额调整同步到我的余额和余额流水', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    final adjustment = store.submitBalanceAdjustment(
      tenantName: defaultBusinessTenantName,
      direction: BalanceAdjustmentDirection.increase,
      amount: 200,
      reason: '线下补偿',
      referenceNo: 'ADJ-2026-001',
      applicationName: '交易服务',
    );

    await tester.pumpWidget(wrap(MyBalancePage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('my-balance-amount'))).data,
      '¥ 3825',
    );
    expect(
      tester
          .widget<Text>(
            find.byKey(const ValueKey('my-balance-detail-adjustment')),
          )
          .data,
      '+ ¥ 200',
    );

    await tester.pumpWidget(wrap(BalanceLedgerPage(billingStore: store)));
    await tester.pumpAndSettle();
    final entry = store
        .balanceLedgerFor(
          tenantName: defaultBusinessTenantName,
          businessType: BalanceLedgerBusinessType.manualAdjustment,
        )
        .single;
    expect(entry.relatedOrderId, adjustment.id);
    expect(
      find.byKey(ValueKey('business-balance-ledger-entry-${entry.id}')),
      findsOneWidget,
    );
    expect(find.text('余额调整'), findsWidgets);
    expect(find.text('交易服务'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('余额流水展示当前租户流水并支持搜索和方向筛选', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    final recharge = store.submitRecharge(
      tenantName: defaultBusinessTenantName,
      amount: 100,
      method: '微信',
    );
    final latestEntry = store
        .balanceLedgerFor(tenantName: defaultBusinessTenantName)
        .first;

    await tester.pumpWidget(wrap(BalanceLedgerPage(billingStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('余额流水'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('business-balance-ledger-search')),
      findsOneWidget,
    );
    expect(find.text('交易时间'), findsOneWidget);
    expect(find.text('方向'), findsOneWidget);
    expect(find.text('业务类型'), findsOneWidget);
    expect(find.text('关联单号'), findsOneWidget);
    expect(find.text('渠道 / 卡包'), findsOneWidget);
    expect(find.text('变动前余额'), findsOneWidget);
    expect(find.text('变动后余额'), findsOneWidget);
    expect(find.text(recharge.id), findsOneWidget);
    expect(
      tester
          .widget<Text>(
            find.byKey(
              ValueKey('business-balance-ledger-amount-${latestEntry.id}'),
            ),
          )
          .data,
      '+ ¥ 100',
    );

    await tester.enterText(
      find.byKey(const ValueKey('business-balance-ledger-search')),
      recharge.id,
    );
    await tester.pumpAndSettle();
    expect(find.text(recharge.id), findsWidgets);
    expect(
      find.byKey(ValueKey('business-balance-ledger-entry-${latestEntry.id}')),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('business-balance-ledger-search')),
      '不存在的流水',
    );
    await tester.pumpAndSettle();
    expect(find.text('暂无符合条件的余额流水'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('business-balance-ledger-search')),
      '',
    );
    await tester.tap(
      find.byKey(const ValueKey('business-balance-ledger-direction')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('支出').last);
    await tester.pumpAndSettle();
    expect(find.text(recharge.id), findsNothing);
    expect(find.text('消费'), findsNWidgets(2));
    expect(find.text('TOS广告主'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('business-balance-ledger-reset')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('卡包管理支持分类筛选、添加、默认、停用与移除', (tester) async {
    useDesktopViewport(tester);
    final walletStore = CardWalletStore();
    addTearDown(walletStore.dispose);

    await tester.pumpWidget(wrap(CardWalletPage(store: walletStore)));
    await tester.pumpAndSettle();
    expect(find.text('卡包管理'), findsOneWidget);
    expect(find.textContaining('支付宝'), findsWidgets);
    expect(find.textContaining('微信'), findsWidgets);
    expect(find.textContaining('MOMO'), findsWidgets);
    expect(find.text('借记卡'), findsWidgets);
    expect(find.text('信用卡'), findsWidgets);

    await tester.tap(
      find.byKey(const ValueKey('card-wallet-filter-mobileWallet')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('card-wallet-row-CW0001')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('card-wallet-row-CW0004')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('card-wallet-filter-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('card-wallet-add-open')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('card-wallet-add-dialog')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('card-wallet-form-category-creditCard')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('card-wallet-form-provider-信用卡')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('card-wallet-form-name')),
      '采购信用卡',
    );
    await tester.enterText(
      find.byKey(const ValueKey('card-wallet-form-number')),
      '6225888899995632',
    );
    await tester.enterText(
      find.byKey(const ValueKey('card-wallet-form-holder')),
      '星云科技有限公司',
    );
    await tester.tap(find.byKey(const ValueKey('card-wallet-form-submit')));
    await tester.pumpAndSettle();

    final created = walletStore.accounts.first;
    expect(created.id, 'CW0101');
    expect(created.category, CardWalletCategory.creditCard);
    expect(created.accountNumber, '**** 5632');
    expect(
      find.byKey(const ValueKey('card-wallet-row-CW0101')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('card-wallet-default-CW0101')));
    await tester.pumpAndSettle();
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0101').isDefault,
      isTrue,
    );
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0001').isDefault,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('card-wallet-toggle-CW0101')));
    await tester.pumpAndSettle();
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0101').enabled,
      isFalse,
    );
    expect(
      walletStore.accounts.firstWhere((item) => item.id == 'CW0101').isDefault,
      isFalse,
    );

    await tester.tap(find.byKey(const ValueKey('card-wallet-remove-CW0101')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('card-wallet-remove-confirm')));
    await tester.pumpAndSettle();
    expect(walletStore.accounts.any((item) => item.id == 'CW0101'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('支付申请页面展示待支付记录与应用类型', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(PaymentApplyPage(billingStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('支付申请'), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-apply-open')), findsNothing);
    expect(find.text('申请编号'), findsOneWidget);
    expect(find.text('订单编号'), findsNothing);
    expect(find.text('应用'), findsOneWidget);
    expect(find.text('租户空间'), findsWidgets);
    expect(find.text('充值'), findsWidgets);
    expect(find.text('订阅'), findsWidgets);
    expect(find.text('保证金'), findsWidgets);
    expect(find.text('待付款'), findsNWidgets(2));
    expect(
      find.text('1797800000001SubscriptionXingYunPayable'),
      findsOneWidget,
    );
    expect(find.text('1797800000002DepositXingYunPayable'), findsOneWidget);
    expect(find.text('1797747247484SuZXppAwhBjZDuJ'), findsNothing);
    expect(find.text('1795872430578VrPzERFruKtowcl'), findsOneWidget);
    const subscriptionId = '1797800000001SubscriptionXingYunPayable';
    const depositId = '1797800000002DepositXingYunPayable';
    const cancelledId = '1795872430578VrPzERFruKtowcl';
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(ValueKey('payment-apply-select-$cancelledId')),
          )
          .onChanged,
      isNull,
    );
    final batchPayButton = find.descendant(
      of: find.byKey(const ValueKey('payment-apply-batch-pay')),
      matching: find.byType(FilledButton),
    );
    expect(find.text('支付'), findsOneWidget);
    expect(tester.widget<FilledButton>(batchPayButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('payment-apply-select-all')));
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(batchPayButton).onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('payment-apply-batch-pay')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('payment-apply-method-dialog')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-apply-method-余额支付')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-apply-method-微信')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-apply-method-支付宝')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('payment-apply-method-对公转账')),
      findsOneWidget,
    );
    expect(find.textContaining('2 笔申请'), findsOneWidget);
    expect(find.textContaining('¥ 1299'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('payment-apply-method-confirm')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('payment-apply-phone-dialog')),
      findsOneWidget,
    );
    expect(find.textContaining('139******28'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('payment-apply-send-code')));
    await tester.pumpAndSettle();
    expect(find.textContaining('验证码已发送'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('payment-apply-phone-code')),
      '123456',
    );
    await tester.tap(find.byKey(const ValueKey('payment-apply-verify-pay')));
    await tester.pumpAndSettle();

    expect(find.text('待付款'), findsNothing);
    expect(
      find.byKey(ValueKey('payment-apply-bill-$subscriptionId')),
      findsNothing,
    );
    expect(find.byKey(ValueKey('payment-apply-bill-$depositId')), findsNothing);
    expect(
      store
          .billsFor(tenantName: defaultBusinessTenantName)
          .firstWhere((bill) => bill.id == subscriptionId)
          .status,
      RechargeBillStatus.success,
    );
    expect(
      store
          .billsFor(tenantName: defaultBusinessTenantName)
          .firstWhere((bill) => bill.id == depositId)
          .status,
      RechargeBillStatus.success,
    );
    expect(
      store
          .billsFor(tenantName: defaultBusinessTenantName)
          .firstWhere((bill) => bill.id == subscriptionId)
          .method,
      '余额支付',
    );
    expect(store.balanceDeduction(defaultBusinessTenantName), 1299);
    expect(store.accountBalance(defaultBusinessTenantName), 2326);
    await tester.pumpWidget(wrap(RechargeBillsPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('billing-bill-$subscriptionId')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('billing-bill-$depositId')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('批量付款选择非余额方式时不触发手机验证', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    const subscriptionId = '1797800000001SubscriptionXingYunPayable';

    await tester.pumpWidget(wrap(PaymentApplyPage(billingStore: store)));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(ValueKey('payment-apply-select-$subscriptionId')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('payment-apply-batch-pay')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('payment-apply-method-微信')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('payment-apply-method-confirm')),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('payment-apply-phone-dialog')),
      findsNothing,
    );
    final bill = store
        .billsFor(tenantName: defaultBusinessTenantName)
        .firstWhere((item) => item.id == subscriptionId);
    expect(bill.status, RechargeBillStatus.success);
    expect(bill.method, '微信');
    expect(store.balanceDeduction(defaultBusinessTenantName), 0);
    expect(store.accountBalance(defaultBusinessTenantName), 3625);
    expect(tester.takeException(), isNull);
  });

  testWidgets('我的余额充值子视图支持在线充值与对公汇款并更新余额', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(MyBalancePage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('my-balance-recharge-open')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('my-balance-recharge-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('recharge-back')), findsOneWidget);
    expect(find.text('在线充值'), findsOneWidget);
    expect(find.byKey(const ValueKey('recharge-tab-online')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('recharge-tab-corporate')),
      findsOneWidget,
    );
    expect(find.text('¥10'), findsOneWidget);
    expect(find.text('支付宝'), findsOneWidget);
    expect(find.text('微信支付'), findsOneWidget);
    expect(find.byKey(const ValueKey('recharge-submit')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recharge-tab-corporate')));
    await tester.pumpAndSettle();
    expect(find.text('对公汇款信息'), findsOneWidget);
    expect(find.byKey(const ValueKey('recharge-copy-bank')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('recharge-transfer-payer')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('recharge-transfer-serial')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('recharge-amount-100')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('recharge-transfer-payer')),
      '星云科技有限公司',
    );
    await tester.enterText(
      find.byKey(const ValueKey('recharge-transfer-serial')),
      'CMB202612250001',
    );
    await tester.enterText(
      find.byKey(const ValueKey('recharge-transfer-remark')),
      '12月平台充值',
    );
    final transferSubmit = find.byKey(
      const ValueKey('recharge-transfer-submit'),
    );
    await tester.ensureVisible(transferSubmit);
    await tester.pumpAndSettle();
    await tester.tap(transferSubmit);
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('recharge-transfer-success-dialog')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('recharge-transfer-success-confirm')),
    );
    await tester.pumpAndSettle();
    final transferBill = store
        .billsFor(tenantName: defaultBusinessTenantName)
        .first;
    expect(transferBill.id, startsWith('BT2026'));
    expect(transferBill.method, '对公转账');
    expect(transferBill.amount, 100);
    expect(transferBill.status, RechargeBillStatus.pending);
    expect(transferBill.bankSerial, 'CMB202612250001');
    expect(store.rechargeTotal(defaultBusinessTenantName), 2795);
    expect(find.text('我的余额'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('my-balance-amount'))).data,
      '¥ 3625',
    );

    await tester.pumpWidget(wrap(PaymentApplyPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(
      find.byKey(ValueKey('payment-apply-bill-${transferBill.id}')),
      findsOneWidget,
    );

    await tester.pumpWidget(wrap(MyBalancePage(billingStore: store)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my-balance-recharge-open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recharge-tab-online')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recharge-amount-100')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recharge-method-微信')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('recharge-submit')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('recharge-success-dialog')),
      findsOneWidget,
    );
    expect(find.textContaining('充值 ¥ 100'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('recharge-success-confirm')));
    await tester.pumpAndSettle();
    expect(find.text('我的余额'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('my-balance-amount'))).data,
      '¥ 3725',
    );

    final bill = store.billsFor(tenantName: defaultBusinessTenantName).first;
    expect(bill.kind, RechargeBillKind.recharge);
    expect(bill.amount, 100);
    expect(bill.method, '微信');
    expect(bill.status, RechargeBillStatus.success);
    await tester.pumpWidget(wrap(PaymentApplyPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('payment-apply-bill-${bill.id}')), findsNothing);
    await tester.pumpWidget(wrap(RechargeBillsPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('billing-bill-${bill.id}')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('充值子视图按收款类型读取独立限额', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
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

    await tester.pumpWidget(wrap(MyBalancePage(billingStore: store)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('my-balance-recharge-open')));
    await tester.pumpAndSettle();
    expect(find.text('单笔充值限额 ¥10 - ¥50000'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('recharge-method-微信')));
    await tester.pumpAndSettle();
    expect(find.text('单笔充值限额 ¥50 - ¥500'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('recharge-amount-10')))
          .onSelected,
      isNull,
    );

    await tester.tap(find.byKey(const ValueKey('recharge-tab-corporate')));
    await tester.pumpAndSettle();
    expect(find.text('单笔充值限额 ¥200 - ¥5000'), findsOneWidget);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const ValueKey('recharge-amount-100')))
          .onSelected,
      isNull,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('收款账单仅展示已成功的结算收款与已完成退款', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(ReceiptBillsPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(find.text('收款账单'), findsOneWidget);
    expect(find.text('类型'), findsOneWidget);
    expect(find.text('付款编号'), findsOneWidget);
    expect(find.text('应用'), findsOneWidget);
    expect(find.text('租户空间'), findsWidgets);
    expect(find.text('结算收款'), findsWidgets);
    expect(find.text('ST202612240001'), findsNothing);
    expect(find.text('ST202612190002'), findsOneWidget);
    expect(find.text('ST202612120003'), findsOneWidget);
    expect(find.text('银行转账'), findsWidgets);
    expect(find.text('处理中'), findsNothing);

    final request = store.requestRefund(
      tenantName: defaultBusinessTenantName,
      reason: '停止使用',
    );
    await tester.pumpAndSettle();
    expect(find.text(request.id), findsNothing);

    store.approveRefundRequest(request.id);
    store.completeRefundRequest(request.id);
    await tester.pumpAndSettle();
    expect(find.text('退款'), findsOneWidget);
    expect(find.text(request.id), findsOneWidget);
    expect(find.text('原路退回'), findsOneWidget);
    expect(find.text('¥ 475'), findsOneWidget);
    expect(find.text('已退款'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('提交开票申请后占用额度并切换至开票记录', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsPage(
          billingStore: store,
          initialTab: InvoiceCenterTab.apply,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('invoice-tab-apply')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-tab-records')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-apply-back')), findsOneWidget);
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('invoice-available-amount')))
          .data,
      '¥ 1975',
    );
    await tester.tap(find.byKey(const ValueKey('invoice-mode-consumption')));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('invoice-available-amount')))
          .data,
      '¥ 680',
    );
    await tester.tap(find.byKey(const ValueKey('invoice-mode-recharge')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('invoice-amount')), '100');
    await tester.enterText(
      find.byKey(const ValueKey('invoice-email')),
      'finance@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('invoice-title')),
      '测试企业有限公司',
    );
    await tester.enterText(
      find.byKey(const ValueKey('invoice-taxpayer')),
      '91440300MA5F8Q2K9X',
    );
    await tester.enterText(
      find.byKey(const ValueKey('invoice-remark')),
      '合同编号：HT-2026-001',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('invoice-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('invoice-submit')));
    await tester.pumpAndSettle();

    final created = store
        .invoicesFor(tenantName: defaultBusinessTenantName)
        .first;
    expect(created.amount, 100);
    expect(created.status, InvoiceStatus.pending);
    expect(created.title, '测试企业有限公司');
    expect(created.remark, '合同编号：HT-2026-001');
    expect(find.text('测试企业有限公司'), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-submit')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-apply-open')), findsOneWidget);
    expect(
      find.byKey(ValueKey('invoice-record-${created.id}')),
      findsOneWidget,
    );
    expect(find.textContaining('开票申请已提交'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('个人抬头自动填充个人并隐藏专票、税号和抬头查询入口', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsPage(
          billingStore: store,
          initialTab: InvoiceCenterTab.apply,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final individualTab = find.byKey(
      const ValueKey('invoice-title-individual'),
    );
    await tester.ensureVisible(individualTab);
    await tester.pumpAndSettle();
    await tester.tap(individualTab);
    await tester.pumpAndSettle();

    final personalTitle = tester.widget<TextField>(
      find.byKey(const ValueKey('invoice-title')),
    );
    expect(personalTitle.controller?.text, '个人');
    expect(personalTitle.readOnly, isTrue);
    expect(find.byKey(const ValueKey('invoice-taxpayer')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-type-special')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-title-help')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-title-options')), findsNothing);

    final companyTab = find.byKey(const ValueKey('invoice-title-company'));
    await tester.ensureVisible(companyTab);
    await tester.pumpAndSettle();
    await tester.tap(companyTab);
    await tester.pumpAndSettle();

    final companyTitle = tester.widget<TextField>(
      find.byKey(const ValueKey('invoice-title')),
    );
    expect(companyTitle.controller?.text, isEmpty);
    expect(companyTitle.readOnly, isFalse);
    expect(find.byKey(const ValueKey('invoice-taxpayer')), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-type-special')), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-title-help')), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-title-options')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('企业抬头可复用历史抬头，备注示意图可查看并随申请保存', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsPage(
          billingStore: store,
          initialTab: InvoiceCenterTab.apply,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final titleHelp = find.byKey(const ValueKey('invoice-title-help'));
    await tester.ensureVisible(titleHelp);
    await tester.pumpAndSettle();
    await tester.tap(titleHelp);
    await tester.pumpAndSettle();
    expect(find.text('如何填写发票抬头？'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('invoice-title-help-close')));
    await tester.pumpAndSettle();

    final titleOptions = find.byKey(const ValueKey('invoice-title-options'));
    await tester.ensureVisible(titleOptions);
    await tester.pumpAndSettle();
    await tester.tap(titleOptions);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('invoice-title-option-26332026001234567892')),
    );
    await tester.pumpAndSettle();

    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('invoice-title')))
          .controller
          ?.text,
      '星云科技有限公司',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('invoice-taxpayer')))
          .controller
          ?.text,
      '91440300MA5G2T7C1M',
    );
    expect(
      tester
          .widget<TextField>(find.byKey(const ValueKey('invoice-email')))
          .controller
          ?.text,
      'finance@xingyun.example',
    );

    final remarkExample = find.byKey(const ValueKey('invoice-remark-example'));
    await tester.ensureVisible(remarkExample);
    await tester.pumpAndSettle();
    await tester.tap(remarkExample);
    await tester.pumpAndSettle();
    expect(find.text('发票备注栏示意图'), findsOneWidget);
    expect(find.textContaining('合同编号：HT-2026-001'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('invoice-remark-example-close')),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const ValueKey('invoice-amount')), '100');
    await tester.enterText(
      find.byKey(const ValueKey('invoice-remark')),
      '项目名称：平台服务费',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('invoice-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('invoice-submit')));
    await tester.pumpAndSettle();

    final created = store
        .invoicesFor(tenantName: defaultBusinessTenantName)
        .first;
    expect(created.title, '星云科技有限公司');
    expect(created.taxpayerId, '91440300MA5G2T7C1M');
    expect(created.email, 'finance@xingyun.example');
    expect(created.remark, '项目名称：平台服务费');
    expect(tester.takeException(), isNull);
  });

  testWidgets('收款申请提交后进入平台付款审核，成功后才进入收款账单', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(ReceiptApplyPage(billingStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('收款申请'), findsOneWidget);
    expect(find.byKey(const ValueKey('receipt-apply-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('receipt-apply-submit')), findsNothing);
    expect(find.text('申请编号'), findsOneWidget);
    expect(find.text('应用'), findsOneWidget);
    expect(find.text('TOS店铺'), findsWidgets);
    expect(find.text('ST202612240001'), findsOneWidget);
    expect(find.text('ST202612190002'), findsNothing);
    expect(find.text('ST202612120003'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('receipt-apply-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('receipt-apply-back')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('receipt-apply-method-银行转账')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('receipt-apply-method-微信')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('receipt-apply-method-支付宝')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('receipt-apply-available')))
          .data,
      '¥ 2745',
    );
    final submit = find.byKey(const ValueKey('receipt-apply-submit'));
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('receipt-apply-application')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TOS广告主 · 编号 tos-advertiser').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('receipt-apply-available')))
          .data,
      '¥ 0',
    );
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);
    expect(find.text('该订阅应用暂无已完成结算订单，暂不可收款。'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('receipt-apply-application')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TOS店铺 · 编号 tos-store').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Text>(find.byKey(const ValueKey('receipt-apply-available')))
          .data,
      '¥ 1200',
    );
    expect(
      find.byKey(const ValueKey('receipt-apply-order-summary')),
      findsOneWidget,
    );
    expect(tester.widget<FilledButton>(submit).onPressed, isNotNull);
    expect(find.textContaining('5 笔已完成结算订单'), findsOneWidget);
    expect(find.textContaining('SO202612220005'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('receipt-apply-method-微信')));
    await tester.pumpAndSettle();
    expect(find.textContaining('结算周期 T+1'), findsOneWidget);
    await tester.enterText(
      find.byKey(const ValueKey('receipt-apply-amount')),
      '600',
    );
    await tester.enterText(
      find.byKey(const ValueKey('receipt-apply-remark')),
      '12月服务结算',
    );
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('receipt-apply-success-dialog')),
      findsOneWidget,
    );
    expect(find.textContaining('5 笔订单数据'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('receipt-apply-success-confirm')),
    );
    await tester.pumpAndSettle();

    final request = store.settlementBills.first;
    expect(request.id, startsWith('ST2026'));
    expect(request.amount, 600);
    expect(request.method, '微信');
    expect(request.cycle, 'T+1');
    expect(request.remark, '12月服务结算');
    expect(request.applicationName, 'TOS店铺');
    expect(request.applicationId, 'tos-store');
    expect(request.settlementOrderIds, hasLength(5));
    expect(request.status, SettlementBillStatus.processing);
    final applicationRow = find.byKey(
      ValueKey('receipt-apply-bill-${request.id}'),
    );
    expect(applicationRow, findsOneWidget);
    expect(
      find.descendant(of: applicationRow, matching: find.text('处理中')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(ValueKey('receipt-apply-detail-${request.id}')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(ValueKey('receipt-apply-detail-dialog-${request.id}')),
      findsOneWidget,
    );
    expect(find.text('收款申请详情'), findsOneWidget);
    expect(find.text('TOS店铺 · 编号 tos-store'), findsOneWidget);
    expect(find.text('5 笔'), findsOneWidget);
    expect(find.textContaining('SO202612220005'), findsOneWidget);
    expect(find.text('12月服务结算'), findsOneWidget);
    await tester.tap(
      find.byKey(ValueKey('receipt-apply-detail-close-${request.id}')),
    );
    await tester.pumpAndSettle();

    await tester.pumpWidget(wrap(ReceiptBillsPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(find.text(request.id), findsNothing);

    store.approveSettlementBill(request.id);
    store.batchPaySettlementBills([request.id]);
    await tester.pumpAndSettle();
    final row = find.byKey(ValueKey('settlement-billing-bill-${request.id}'));
    expect(row, findsOneWidget);
    expect(find.descendant(of: row, matching: find.text('成功')), findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text('结算收款')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: row, matching: find.text('TOS店铺')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('收款申请支持勾选处理中记录并批量撤销', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    const processingId = 'ST202612240001';

    await tester.pumpWidget(wrap(ReceiptApplyPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey('receipt-apply-select-$processingId')),
          )
          .onChanged,
      isNotNull,
    );
    final withdrawButton = find.descendant(
      of: find.byKey(const ValueKey('receipt-apply-withdraw')),
      matching: find.byType(OutlinedButton),
    );
    expect(tester.widget<OutlinedButton>(withdrawButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('receipt-apply-select-all')));
    await tester.pumpAndSettle();
    expect(tester.widget<OutlinedButton>(withdrawButton).onPressed, isNotNull);
    await tester.tap(find.byKey(const ValueKey('receipt-apply-withdraw')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('receipt-apply-withdraw-dialog')),
      findsOneWidget,
    );
    expect(find.textContaining('1 笔收款申请'), findsOneWidget);
    await tester.tap(
      find.byKey(const ValueKey('receipt-apply-withdraw-confirm')),
    );
    await tester.pumpAndSettle();

    final cancelled = store.settlementBills.firstWhere(
      (bill) => bill.id == processingId,
    );
    expect(cancelled.status, SettlementBillStatus.cancelled);
    expect(cancelled.reviewNote, '租户撤销申请');
    final row = find.byKey(ValueKey('receipt-apply-bill-$processingId'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text('已取消')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<Checkbox>(
            find.byKey(const ValueKey('receipt-apply-select-$processingId')),
          )
          .onChanged,
      isNull,
    );
    expect(tester.widget<OutlinedButton>(withdrawButton).onPressed, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('开票表单校验可开票额度与邮箱格式', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    final initialCount = store.invoiceRecords.length;

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsPage(
          billingStore: store,
          initialTab: InvoiceCenterTab.apply,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('invoice-amount')),
      '5000',
    );
    await tester.enterText(
      find.byKey(const ValueKey('invoice-email')),
      'invalid-email',
    );
    await tester.enterText(
      find.byKey(const ValueKey('invoice-title')),
      '测试企业有限公司',
    );
    await tester.enterText(
      find.byKey(const ValueKey('invoice-taxpayer')),
      '91440300MA5F8Q2K9X',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('invoice-submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('invoice-submit')));
    await tester.pumpAndSettle();

    expect(store.invoiceRecords.length, initialCount);
    expect(find.text('开票金额不能超过可开票金额 ¥ 1975'), findsOneWidget);
    expect(find.text('请输入正确的邮箱地址'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('付款与开票策略会约束收款申请入口和开票选项', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);
    store.updatePaymentRules(
      store.paymentRules.copyWith(allowRefund: false, payoutMethods: {'微信'}),
    );
    store.updateInvoiceRules(
      store.invoiceRules.copyWith(
        allowConsumptionMode: false,
        allowPersonalTitle: false,
        allowSpecialInvoice: false,
      ),
    );

    await tester.pumpWidget(wrap(RechargeBillsPage(billingStore: store)));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('billing-refund')), findsNothing);

    await tester.pumpWidget(wrap(ReceiptApplyPage(billingStore: store)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('receipt-apply-open')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('receipt-apply-method-微信')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('receipt-apply-method-银行转账')),
      findsNothing,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const ValueKey('receipt-apply-submit')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.pumpWidget(
      wrap(
        InvoiceRecordsPage(
          billingStore: store,
          initialTab: InvoiceCenterTab.apply,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('invoice-mode-consumption')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('invoice-title-individual')),
      findsNothing,
    );
    expect(find.byKey(const ValueKey('invoice-type-special')), findsNothing);
    expect(find.textContaining('需经商业运营审核'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('开票记录通过申请开票按钮进入子视图并返回', (tester) async {
    useDesktopViewport(tester);
    final store = createStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(InvoiceRecordsPage(billingStore: store)));
    await tester.pumpAndSettle();

    expect(find.text('申请开票'), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-tab-apply')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-tab-records')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-apply-open')), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-submit')), findsNothing);
    const invoiceId = '26332000005095216561';
    final row = find.byKey(const ValueKey('invoice-record-$invoiceId'));
    expect(row, findsOneWidget);
    expect(
      find.descendant(of: row, matching: find.text('已完成')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('invoice-apply-open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('invoice-apply-back')), findsOneWidget);
    expect(find.byKey(const ValueKey('invoice-submit')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('invoice-available-amount')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('invoice-apply-back')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('invoice-submit')), findsNothing);
    expect(find.byKey(const ValueKey('invoice-apply-open')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('invoice-record-$invoiceId')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('invoice-void-$invoiceId')));
    await tester.pumpAndSettle();
    expect(find.text('作废发票'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('invoice-confirm-void')));
    await tester.pumpAndSettle();

    expect(
      store.invoiceRecords
          .firstWhere((record) => record.id == invoiceId)
          .status,
      InvoiceStatus.voided,
    );
    expect(
      find.descendant(of: row, matching: find.text('已作废')),
      findsOneWidget,
    );

    const rejectedId = '26332026001234567892';
    final reasonAction = find.byKey(
      const ValueKey('invoice-reason-$rejectedId'),
    );
    await tester.ensureVisible(reasonAction);
    await tester.pumpAndSettle();
    await tester.tap(reasonAction);
    await tester.pumpAndSettle();
    expect(find.text('驳回原因'), findsOneWidget);
    expect(find.textContaining('发票抬头与实名认证信息不一致'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, '关闭'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('财务相关菜单与旧申请开票深链接可打开并归入一级分组', (tester) async {
    useDesktopViewport(tester);
    for (final (location, marker) in const [
      (
        '/business/recharge',
        'payment-apply-bill-1797800000002DepositXingYunPayable',
      ),
      (
        '/business/recharge-billing',
        'billing-bill-1797747247484SuZXppAwhBjZDuJ',
      ),
      ('/business/receipt-billing', 'settlement-billing-bill-ST202612190002'),
      ('/business/my-balance', 'my-balance-amount'),
      ('/business/balance-ledger', 'business-balance-ledger-search'),
      ('/business/card-wallet', 'card-wallet-add-open'),
      ('/business/receipt-apply', 'receipt-apply-open'),
      ('/business/refund-billing', 'settlement-billing-bill-ST202612190002'),
      ('/business/refund-management', 'settlement-billing-bill-ST202612190002'),
      ('/business/refund-apply', 'settlement-billing-bill-ST202612190002'),
      (
        '/business/receipt-billing?apply=1',
        'settlement-billing-bill-ST202612190002',
      ),
      ('/business/invoice-apply', 'invoice-submit'),
      ('/business/invoice-records', 'invoice-record-26332000005095216561'),
    ]) {
      await tester.pumpWidget(
        BusinessApp(key: ValueKey(location), initialLocation: location),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(marker)), findsOneWidget);
      expect(find.byKey(const ValueKey('business-group-我的钱包')), findsOneWidget);
      expect(find.byKey(const ValueKey('business-group-外部收支')), findsOneWidget);
      expect(find.byKey(const ValueKey('business-group-财务')), findsNothing);
      expect(find.byKey(const ValueKey('business-group-发票')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('business-nav-rechargeBilling')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-recharge')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-receiptBilling')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-receiptApply')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-myBalance')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-balanceLedger')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-cardWallet')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('business-nav-refundApply')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('business-nav-refundBilling')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('business-nav-refundManagement')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('business-nav-invoiceApply')),
        findsNothing,
      );
      expect(
        find.byKey(const ValueKey('business-nav-invoiceRecords')),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });
}
