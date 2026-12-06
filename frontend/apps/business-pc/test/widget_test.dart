import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_business_pc/main.dart';

void main() {
  testWidgets('业务工作台展示三个业务域入口', (tester) async {
    await tester.pumpWidget(const BusinessApp());

    expect(find.text('RuoQi-Business'), findsOneWidget);
    expect(find.byType(RuQiBrandMark), findsOneWidget);
    expect(find.text('business-pc · v1.0.0'), findsNothing);
    for (final title in ['客户', '商户', '伙伴']) {
      expect(find.text(title), findsOneWidget, reason: '应有 $title 入口');
    }
  });

  testWidgets('入口卡片在弹窗内打开对应原型', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('伙伴'));
    await tester.pumpAndSettle();

    // 弹窗 = 控制台顶栏（标题 + 返回工作台）+ 原型正文
    expect(find.text('伙伴 PC — 合作伙伴中心'), findsOneWidget);
    expect(find.byTooltip('返回工作台'), findsOneWidget);
    // 工作台仍在弹窗之后
    expect(find.text('业务工作台'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.radio_button_checked_rounded));
    await tester.pumpAndSettle();
    expect(find.text('伙伴 PC — 合作伙伴中心'), findsNothing);
    expect(find.text('业务工作台'), findsOneWidget);
  });

  testWidgets('默认浅色，顶栏背景模式切到暗色', (tester) async {
    await tester.pumpWidget(const BusinessApp());

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.tap(find.byTooltip('暗色'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('控制台顶栏应用菜单可切换业务应用', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('伙伴'));
    await tester.pumpAndSettle();
    expect(find.text('伙伴 PC — 合作伙伴中心'), findsOneWidget);
    expect(find.byTooltip('切换应用'), findsOneWidget);

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, '伙伴'), findsOneWidget);
    await tester.tap(find.widgetWithText(MenuItemButton, '客户'));
    await tester.pumpAndSettle();
    expect(find.text('客户 PC — 营销落地页'), findsOneWidget);
    expect(find.text('伙伴 PC — 合作伙伴中心'), findsNothing);

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, '伙伴'));
    await tester.pumpAndSettle();
    expect(find.text('伙伴 PC — 合作伙伴中心'), findsOneWidget);
  });

  testWidgets('亮色和暗色主题默认使用紫色强调色', (tester) async {
    await tester.pumpWidget(const BusinessApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    const purple = Color(0xFF9333EA);
    expect(app.theme!.colorScheme.primary, purple);
    expect(app.darkTheme!.colorScheme.primary, purple);
  });
}
