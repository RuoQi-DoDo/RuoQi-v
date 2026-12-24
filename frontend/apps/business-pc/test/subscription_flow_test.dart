import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/main.dart';

String _currentLocation(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  final router = app.routerConfig! as GoRouter;
  return router.routerDelegate.currentConfiguration.uri.toString();
}

void main() {
  testWidgets('工作台展示已开通订阅，我的订阅与订阅计费独立', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('business-nav-participation')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('business-nav-subscription')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('business-nav-billing')), findsOneWidget);
    expect(find.text('工作台'), findsWidgets);
    expect(find.text('AmieMall'), findsWidgets);
    expect(find.text('审核中'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('business-nav-subscription')));
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/business/subscription');
    expect(find.text('我的订阅'), findsWidgets);
    expect(find.textContaining('AmieMall 主店铺'), findsOneWidget);
    expect(find.text('已开通'), findsWidgets);
    expect(find.text('审核中'), findsOneWidget);
    expect(find.text('已退出'), findsNothing);
    expect(find.text('已退订'), findsOneWidget);
    expect(find.text('已过期'), findsOneWidget);
    expect(find.text('已拒绝'), findsOneWidget);
    expect(find.text('异常'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('已退订')).dx,
      greaterThan(tester.getTopLeft(find.text('异常')).dx),
      reason: '已退订应位于筛选栏最后',
    );
    expect(find.text('进入工作台'), findsNothing);
    expect(find.text('查看订阅计费'), findsNothing);
    expect(find.text('发现应用'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '发现应用'));
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/business/market');
    expect(find.text('应用市场'), findsWidgets);
    expect(find.text('用户授权'), findsOneWidget);
    expect(find.text('平台审核'), findsNWidgets(3));
    expect(find.text('重新授权'), findsOneWidget);
    expect(find.text('申请订阅'), findsNWidgets(3));

    await tester.tap(find.byKey(const ValueKey('business-nav-subscription')));
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/business/subscription');

    await tester.tap(find.widgetWithText(TextButton, '申请退订').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '提交申请'));
    await tester.pumpAndSettle();
    expect(find.text('退订申请已提交'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('business-nav-participation')));
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/business/workbench');
    expect(find.text('工作台'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('business-nav-billing')));
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/business/billing');
    expect(find.text('订阅计费'), findsWidgets);
    expect(find.text('账单记录'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '查看').first);
    await tester.pumpAndSettle();
    expect(find.text('账单详情 · INV-0042'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '关闭'));
    await tester.pumpAndSettle();

    expect(find.text('查看我的订阅'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('business-nav-subscription')));
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/business/subscription');
    expect(find.text('我的订阅'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('工作台项目订阅支持续费，应用菜单可维护访问权限', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('AmieMall操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, '订阅管理'));
    await tester.pumpAndSettle();
    expect(find.text('AmieMall · 订阅管理'), findsOneWidget);
    expect(find.textContaining('TospinoMall · 20 个席位'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '续费'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '确认支付'));
    await tester.pumpAndSettle();
    expect(find.text('TospinoMall 续费成功'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('TOS广告主操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, '访问权限'));
    await tester.pumpAndSettle();

    expect(find.text('访问权限 · TOS广告主'), findsOneWidget);
    await tester.tap(find.byType(Checkbox).last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '保存权限'));
    await tester.pumpAndSettle();
    expect(find.textContaining('已保存 3 项访问权限'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('我的订阅页面可独立直达', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const BusinessApp(initialLocation: '/business/subscription'),
    );
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/business/subscription');
    expect(find.text('我的订阅'), findsWidgets);
    expect(find.textContaining('TospinoMall · AmieMall 主店铺'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
