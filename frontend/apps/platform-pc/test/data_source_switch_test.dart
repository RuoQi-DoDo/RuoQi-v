import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/main.dart';

String _currentLocation(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  final router = app.routerConfig! as GoRouter;
  return router.routerDelegate.currentConfiguration.uri.toString();
}

void main() {
  testWidgets('开发数据源入口位于顶栏右侧且默认展示原型', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    expect(find.text('原型'), findsOneWidget);
    final source = tester.getRect(
      find.byKey(const ValueKey('data-source-dev-button')),
    );
    final themeSwitch = tester.getRect(find.byType(RuQiThemeModeSwitch));
    final account = tester.getRect(find.byTooltip('账号菜单'));

    expect(source.top, lessThan(56));
    expect(source.right, lessThan(themeSwitch.left));
    expect(themeSwitch.right, lessThan(account.left));
  });

  testWidgets('关闭开发入口后顶栏不显示数据源', (tester) async {
    await tester.pumpWidget(const PlatformApp(enableDataSourceSwitcher: false));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('data-source-dev-button')), findsNothing);
    expect(find.text('原型'), findsNothing);
  });

  testWidgets('切换开发环境后顶栏显示开发且业务域进入 API 模式', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/system/settings/general'),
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

    expect(
      find.byKey(const ValueKey('data-source-api-pending-system')),
      findsOneWidget,
    );
    expect(find.text('开发'), findsOneWidget);
  });

  testWidgets('切换真实 API 会保留路由并为未接入模块展示待接入态', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/system/settings/general'),
    );
    await tester.pumpAndSettle();
    expect(find.text('实例的基础信息与备案信息。'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('data-source-dev-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试环境').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-source-apply')));
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/platform/system/settings/general');
    expect(
      find.byKey(const ValueKey('data-source-api-pending-system')),
      findsOneWidget,
    );
    expect(find.text('系统管理的真实 API 尚未接入'), findsOneWidget);
    expect(find.text('测试'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('data-source-dev-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('原型数据').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('data-source-apply')));
    await tester.pumpAndSettle();

    expect(find.text('实例的基础信息与备案信息。'), findsOneWidget);
    expect(find.text('原型'), findsOneWidget);
  });

  testWidgets('切换到 API 后主题页仍可正常使用', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/theme'),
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
