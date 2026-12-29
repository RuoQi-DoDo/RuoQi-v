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
  testWidgets('关闭开发入口后顶栏不显示数据源', (tester) async {
    await tester.pumpWidget(const BusinessApp(enableDataSourceSwitcher: false));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('data-source-dev-button')), findsNothing);
    expect(find.text('原型'), findsNothing);
  });

  testWidgets('切换开发环境后保留路由并展示开发状态', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const BusinessApp(initialLocation: '/business/apps/tos-advertiser'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('data-source-dev-button')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('data-source-global-development')),
      findsOneWidget,
    );
    await tester.tap(find.text('开发环境').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-source-apply')));
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/business/apps/tos-advertiser');
    expect(
      find.byKey(const ValueKey('data-source-api-pending-tos-advertiser')),
      findsOneWidget,
    );
    expect(find.text('开发'), findsOneWidget);
  });

  testWidgets('切换真实 API 会保留业务应用路由并展示待接入态', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const BusinessApp(initialLocation: '/business/apps/tos-advertiser'),
    );
    await tester.pumpAndSettle();
    expect(find.text('TOS广告主 PC — IDM 租户业务'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('data-source-dev-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试环境').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-source-apply')));
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/business/apps/tos-advertiser');
    expect(
      find.byKey(const ValueKey('data-source-api-pending-tos-advertiser')),
      findsOneWidget,
    );
    expect(find.text('TOS 广告主的真实 API 尚未接入'), findsOneWidget);
    expect(find.text('测试'), findsOneWidget);
  });

  testWidgets('切换到 API 后主题页仍可正常使用', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const BusinessApp(initialLocation: '/business/theme'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('data-source-dev-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试环境').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-source-apply')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('data-source-api-pending-console')),
      findsNothing,
    );
    expect(find.text('背景模式'), findsOneWidget);
    expect(find.text('当前：紫色'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('theme-accent-青色')));
    await tester.pumpAndSettle();

    expect(find.text('当前：青色'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('强调色'))).colorScheme.primary,
      const Color(0xFF0D9488),
    );
  });
}
