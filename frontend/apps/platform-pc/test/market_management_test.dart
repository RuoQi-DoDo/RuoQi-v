import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/system/domains_module/market_list_page/index.dart';
import 'package:ruoqi_platform_pc/system/domains_module/market_list_page/market_rules_view.dart';

void main() {
  testWidgets('市场商品来自应用域并可上下架', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = TenantApplicationMarketStore.seed();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: MarketListBody(store: store)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('市场商品'), findsWidgets);
    expect(find.text('TosWMS'), findsOneWidget);
    expect(find.text('仓储域'), findsOneWidget);
    expect(find.text('wms'), findsOneWidget);
    expect(find.text('平台审核'), findsWidgets);
    expect(find.text('已上架'), findsWidgets);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('market-actions-toswms')),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('下架').hitTestable());
    await tester.pumpAndSettle();

    expect(store.byId('toswms')!.published, isFalse);
    expect(find.text('已下架'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('市场商品编辑保留应用域来源并允许修改访问模式', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = TenantApplicationMarketStore.seed();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: MarketListBody(store: store)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('market-actions-toserp')),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('编辑').hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('编辑市场商品'), findsOneWidget);
    expect(find.textContaining('市场商品只能关联应用域'), findsOneWidget);
    expect(find.textContaining('企业协同域 / erp'), findsOneWidget);
    expect(find.text('toserp'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('市场规则保存发布约束', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = TenantApplicationMarketStore.seed();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: MarketRulesView(store: store)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('市场规则'), findsWidgets);
    expect(find.text('市场商品必须关联应用域'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('market-rule-active-domain')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('market-rules-save')));
    await tester.tap(find.byKey(const ValueKey('market-rules-save')));
    await tester.pumpAndSettle();

    expect(store.rules.requireActiveDomain, isFalse);
    expect(tester.takeException(), isNull);
  });
}
