import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/console/market/market_page.dart';
import 'package:ruoqi_business_pc/console/market/models/market_app.dart';
import 'package:ruoqi_business_pc/console/workspace_store.dart';

void main() {
  setUp(() {
    TenantApplicationMarketStore.shared.reset();
  });

  tearDown(() {
    TenantApplicationMarketStore.shared.reset();
  });

  test('应用市场访问模式与共享应用策略保持一致', () {
    for (final app in marketApps) {
      final policy = tenantApplicationAccessPolicyById(app.id);
      expect(policy, isNotNull, reason: '${app.name} 缺少共享访问策略');
      expect(app.accessType, policy!.accessType);
      expect(app.authorizationScopes, policy.authorizationScopes);
      expect(policy.domainCode, isNotEmpty);
      expect(app.domainCode, policy.domainCode);
      expect(policy.published, isTrue);
    }
    expect(marketApps.map((app) => app.domainCode).toSet(), {
      'mall',
      'wms',
      'erp',
      'tms',
    }, reason: '应用市场商品应直接映射到已发布的应用域');
    expect(
      marketApps.where((app) => app.usesUserAuthorization).map((app) => app.id),
      ['tospinomall'],
    );
    expect(
      marketApps
          .where((app) => app.requiresPlatformReview)
          .map((app) => app.id)
          .toSet(),
      platformReviewTenantApplications.map((policy) => policy.id).toSet(),
    );
  });

  testWidgets('商城类应用通过用户授权直接开通，不进入平台审核', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final activityStore = ConsoleActivityStore();
    final store = BusinessConsoleStore(activityStore: activityStore);
    addTearDown(() {
      store.dispose();
      activityStore.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: MarketPage(consoleStore: store)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('用户授权'), findsOneWidget);
    expect(find.text('授权后立即可用'), findsOneWidget);
    expect(find.text('平台审核'), findsNWidgets(3));

    await tester.tap(find.text('重新授权'));
    await tester.pumpAndSettle();
    expect(find.text('授权订阅 TospinoMall'), findsOneWidget);
    expect(find.text('读取店铺基础信息'), findsOneWidget);
    expect(find.textContaining('无需提交企业资料'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('market-authorization-confirm')),
    );
    await tester.pumpAndSettle();
    expect(find.text('请先确认授权范围'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('market-authorization-consent')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('market-authorization-confirm')),
    );
    await tester.pumpAndSettle();

    expect(find.text('TospinoMall 授权已完成'), findsOneWidget);
    final record = store.applications.first;
    expect(record.appId, 'tospinomall');
    expect(record.status, '已授权');
    expect(record.cooperationIdentity, '用户授权');
    expect(record.appFields['授权方式'], '用户授权');
    final subscriptions = store.subscriptions
        .where((item) => item.appId == 'tospinomall')
        .toList();
    expect(subscriptions, hasLength(1));
    expect(subscriptions.single.status, '已开通');
    expect(activityStore.entries.first.title, '完成 TospinoMall 应用授权');
    expect(tester.takeException(), isNull);
  });

  testWidgets('业务端应用市场实时反映平台上下架状态', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = BusinessConsoleStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: MarketPage(consoleStore: store)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TosERP'), findsOneWidget);
    TenantApplicationMarketStore.shared.setPublished('toserp', false);
    await tester.pumpAndSettle();
    expect(find.text('TosERP'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
