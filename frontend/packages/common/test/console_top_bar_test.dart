import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

/// 控制台顶栏（规范 §6.7）：品牌 + 标题 + 板块 Tab 在左，
/// 返回工作台按钮固定贴住右上角。
void main() {
  const screen = Size(1440, 900);

  Future<void> pumpTopBar(
    WidgetTester tester, {
    Size size = screen,
    String title = 'XX运营后台',
    List<String> tabs = const [],
    int sectionIndex = 0,
    ValueChanged<int>? onSectionSelected,
    List<String> appLabels = const [],
    int selectedAppIndex = -1,
    ValueChanged<int>? onAppSelected,
    bool showDataSourceSwitcher = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final child = MaterialApp(
      theme: ruoQiTheme(),
      home: Scaffold(
        body: Column(
          children: [
            ConsoleTopBar(
              title: title,
              tabs: tabs,
              sectionIndex: sectionIndex,
              onSectionSelected: onSectionSelected,
              onExit: () {},
              appLabels: appLabels,
              selectedAppIndex: selectedAppIndex,
              onAppSelected: onAppSelected,
            ),
            const Expanded(child: SizedBox()),
          ],
        ),
      ),
    );
    await tester.pumpWidget(
      showDataSourceSwitcher
          ? RuoQiDataSourceScope(
              selection: const RuoQiDataSourceSelection(),
              domains: const [
                RuoQiDataSourceDomain(id: 'system', label: '系统管理'),
              ],
              showSwitcher: true,
              onChanged: (_) {},
              child: child,
            )
          : child,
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

  testWidgets('窄屏且展示完整导航时 Tab 横向滚动且不溢出', (tester) async {
    var selectedTab = -1;
    const tabs = ['设置', '用户', '权限', '菜单', '基础', '渠道', '语言', '日志'];

    await pumpTopBar(
      tester,
      size: const Size(900, 800),
      title: '管理后台',
      tabs: tabs,
      sectionIndex: 0,
      onSectionSelected: (index) => selectedTab = index,
      appLabels: const ['系统管理', '商业运营', 'WMS管理'],
      selectedAppIndex: 0,
      onAppSelected: (_) {},
      showDataSourceSwitcher: true,
    );

    expect(tester.takeException(), isNull);
    final exit = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    expect(900 - exit.right, lessThanOrEqualTo(RuQiSpacing.md + 0.5));

    final tabsView = find.byKey(const ValueKey('console-top-bar-tabs'));
    expect(tabsView, findsOneWidget);
    expect(find.text('日志').hitTestable(), findsNothing);

    await tester.drag(tabsView, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('日志').hitTestable(), findsOneWidget);
    await tester.tap(find.text('日志').hitTestable());
    expect(selectedTab, 7);
    expect(tester.takeException(), isNull);
  });

  testWidgets('窄屏初始选中末尾 Tab 时自动滚入可视区', (tester) async {
    await pumpTopBar(
      tester,
      size: const Size(900, 800),
      title: '管理后台',
      tabs: const ['设置', '用户', '权限', '菜单', '基础', '渠道', '语言', '日志'],
      sectionIndex: 7,
      appLabels: const ['系统管理', '商业运营', 'WMS管理'],
      selectedAppIndex: 0,
      onAppSelected: (_) {},
      showDataSourceSwitcher: true,
    );

    expect(find.text('日志').hitTestable(), findsOneWidget);
    expect(find.text('设置').hitTestable(), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('手机宽度下保留品牌、Tab、数据源和返回入口且不溢出', (tester) async {
    await pumpTopBar(
      tester,
      size: const Size(360, 800),
      title: '管理后台',
      tabs: const ['设置', '用户', '权限', '菜单', '基础', '渠道', '语言', '日志'],
      sectionIndex: 0,
      appLabels: const ['系统管理', '商业运营', 'WMS管理'],
      selectedAppIndex: 0,
      onAppSelected: (_) {},
      showDataSourceSwitcher: true,
    );

    expect(find.text('RuoQi-Platform'), findsNothing);
    expect(find.byType(RuQiBrandMark), findsOneWidget);
    expect(find.byTooltip('切换应用'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('data-source-dev-button')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('console-top-bar-tabs')), findsOneWidget);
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

  testWidgets('品牌直接使用 favicon 的 RQ 标识，不套方框', (tester) async {
    await pumpTopBar(tester);

    expect(find.byType(RuQiBrandMark), findsOneWidget);
    expect(find.byKey(const ValueKey('ruoqi-brand-mark-logo')), findsOneWidget);
    expect(find.byKey(const ValueKey('console-brand-mark')), findsNothing);
    expect(find.byIcon(Icons.bolt_rounded), findsNothing);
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
