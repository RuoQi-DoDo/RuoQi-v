import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 控制台顶栏（规范 §6.7）：品牌 + 标题 + 板块 Tab 在左，
/// 返回工作台按钮固定贴住右上角。
void main() {
  const screen = Size(1440, 900);

  Future<void> pumpTopBar(
    WidgetTester tester, {
    String title = 'XX运营后台',
    List<String> tabs = const [],
    List<String> appLabels = const [],
    int selectedAppIndex = -1,
    ValueChanged<int>? onAppSelected,
  }) async {
    tester.view.physicalSize = screen;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: Column(
            children: [
              ConsoleTopBar(
                title: title,
                tabs: tabs,
                sectionIndex: 0,
                onSectionSelected: (_) {},
                onExit: () {},
                appLabels: appLabels,
                selectedAppIndex: selectedAppIndex,
                onAppSelected: onAppSelected,
              ),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
  }

  /// 返回工作台按钮到窗口右边缘的距离。
  double exitRightGap(WidgetTester tester) {
    final rect = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    return screen.width - rect.right;
  }

  testWidgets('无板块 Tab 时返回工作台按钮贴右上角', (tester) async {
    await pumpTopBar(tester);

    final rect = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    // 顶栏高 56：按钮上半部分位于顶栏内，即右上角而非顶栏中部。
    expect(rect.top, lessThan(28));
    expect(rect.height, lessThanOrEqualTo(56));
    // 右侧只留顶栏内边距，不再被标题 flex 空档推离右边缘。
    expect(exitRightGap(tester), lessThanOrEqualTo(RuQiSpacing.md + 0.5));
    expect(exitRightGap(tester), greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('有板块 Tab 时返回工作台按钮贴右上角', (tester) async {
    await pumpTopBar(
      tester,
      title: 'XX管理后台',
      tabs: const ['设置', '用户', '权限', '菜单', '基础', '语言', '日志'],
    );

    expect(
      exitRightGap(tester),
      lessThanOrEqualTo(RuQiSpacing.md + 0.5),
      reason: 'Tab 数量变化不应把返回工作台按钮推离右上角',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('窄屏下标题省略，返回工作台按钮仍在右上角', (tester) async {
    tester.view.physicalSize = const Size(414, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: Column(
            children: [
              ConsoleTopBar(title: '伙伴 App — 伙伴移动端', onExit: () {}),
              const Expanded(child: SizedBox()),
            ],
          ),
        ),
      ),
    );

    final rect = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    expect(414 - rect.right, lessThanOrEqualTo(RuQiSpacing.md + 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('返回工作台按钮使用小程序图标和中性描边', (tester) async {
    await pumpTopBar(tester);

    expect(find.byTooltip('返回工作台'), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked_rounded), findsOneWidget);
    expect(find.text('返回工作台'), findsNothing);

    final button = tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    final style = button.style!;
    expect(
      style.side!.resolve(const <WidgetState>{}),
      const BorderSide(color: Color(0xFFDBDBDB), width: 1),
    );
    expect(
      style.foregroundColor!.resolve(const <WidgetState>{}),
      const Color(0xFF64748B),
    );
  });

  testWidgets('品牌图标使用圆角品牌方块', (tester) async {
    await pumpTopBar(tester);

    final context = tester.element(
      find.byKey(const ValueKey('console-brand-mark')),
    );
    final theme = Theme.of(context);
    final mark = tester.widget<Container>(
      find.byKey(const ValueKey('console-brand-mark')),
    );
    final decoration = mark.decoration! as BoxDecoration;
    expect(decoration.color, theme.colorScheme.primary);
    expect(
      (decoration.borderRadius! as BorderRadius).topLeft,
      const Radius.circular(8),
    );
    expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
  });

  testWidgets('品牌右侧的应用菜单可切换当前应用', (tester) async {
    var selectedIndex = -1;
    await pumpTopBar(
      tester,
      appLabels: const ['客户', '商户', '伙伴'],
      selectedAppIndex: 0,
      onAppSelected: (index) => selectedIndex = index,
    );

    expect(find.byTooltip('切换应用'), findsOneWidget);
    await tester.tap(find.text('RuoQi'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, '客户'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.tap(find.widgetWithText(MenuItemButton, '伙伴'));
    await tester.pumpAndSettle();
    expect(selectedIndex, 2);
  });
}
