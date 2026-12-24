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
  testWidgets('业务端订阅与计费支持续费、退订与账单联动', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('business-nav-subscription')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('business-nav-subscription')));
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/business/subscription');
    expect(find.text('订阅与计费'), findsWidgets);
    expect(find.textContaining('AmieMall 主店铺'), findsOneWidget);
    expect(find.text('账单记录'), findsOneWidget);
    expect(find.text('TospinoMall'), findsWidgets);

    await tester.tap(find.widgetWithText(TextButton, '申请退订').first);
    await tester.pumpAndSettle();
    expect(find.text('申请退订'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, '提交申请'));
    await tester.pumpAndSettle();

    expect(find.text('退订审核中'), findsWidgets);
    expect(find.text('退订申请已提交'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('工作台项目可直接进入订阅与计费，应用菜单可维护访问权限', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('AmieMall操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, '订阅与计费'));
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/business/subscription');
    expect(find.textContaining('AmieMall 主店铺'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('business-nav-participation')));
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
}
