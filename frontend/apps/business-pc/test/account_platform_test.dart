import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_business_pc/home_page.dart';
import 'package:ruoqi_business_pc/console/team/management/team_management_sidebar.dart';

void main() {
  Widget buildPage() {
    const accent = Color(0xFF9333EA);
    return RuoQiPlatformScope(
      platform: RuoQiPlatform.pc,
      child: MaterialApp(
        theme: ruoQiTheme(accent: accent),
        builder: ruoQiSelectionBuilder,
        home: const HomePage(),
      ),
    );
  }

  testWidgets('IDaaS 账户平台展示项目并使用当前主题主色', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('business-nav-workbench')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('business-nav-participation')));
    await tester.pumpAndSettle();

    expect(find.text('WMS 货主端'), findsOneWidget);
    expect(find.text('我的订阅'), findsWidgets);
    expect(find.text('B2B · 专业版'), findsWidgets);
    expect(find.text('TosERP'), findsOneWidget);
    expect(find.text('创建'), findsNothing);

    final recordsButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, '申请记录'),
    );
    final foreground = recordsButton.style?.foregroundColor?.resolve({});
    expect(foreground, const Color(0xFF9333EA));
    expect(tester.takeException(), isNull);
  });

  testWidgets('团队管理以独立大页面打开并可切换内部菜单', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('business-nav-team')));
    await tester.pumpAndSettle();
    expect(find.text('团队'), findsWidgets);
    expect(find.text('深圳XX有限责任公司'), findsWidgets);
    expect(find.text('团队管理'), findsNothing);

    await tester.tap(find.byTooltip('团队操作').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('管理团队'));
    await tester.pumpAndSettle();

    expect(find.text('团队管理'), findsOneWidget);
    expect(find.text('团队项目'), findsWidgets);
    expect(find.text('我是店铺名称'), findsWidgets);
    expect(tester.getSize(find.byType(TeamManagementSidebar)).width, 208);
    Finder inTeamSidebar(String label) => find.descendant(
      of: find.byType(TeamManagementSidebar),
      matching: find.text(label),
    );
    expect(inTeamSidebar('资质管理'), findsNothing);
    expect(inTeamSidebar('应用市场'), findsNothing);
    final selectedNav = find.byKey(const ValueKey('team-management-nav-0'));
    final selectedBackground = tester.widget<AnimatedContainer>(
      find
          .descendant(of: selectedNav, matching: find.byType(AnimatedContainer))
          .first,
    );
    expect(
      (selectedBackground.decoration as BoxDecoration?)?.color,
      Theme.of(tester.element(selectedNav)).colorScheme.primaryContainer,
    );
    expect(find.byKey(const ValueKey('team-management-nav-3')), findsOneWidget);
    final projectTitle = tester.widget<Text>(find.text('我是店铺名称').first);
    expect(projectTitle.style?.fontSize, 15);

    await tester.tap(find.byTooltip('切换团队'));
    await tester.pumpAndSettle();
    final selectedTeamItem = find.byKey(const ValueKey('team-switch-option-0'));
    expect(
      tester
          .widget<MenuItemButton>(selectedTeamItem)
          .style
          ?.backgroundColor
          ?.resolve({}),
      Theme.of(tester.element(selectedTeamItem)).colorScheme.primaryContainer,
    );
    expect(
      find.descendant(
        of: selectedTeamItem,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('team-switch-option-2')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('team-switch-option-2')));
    await tester.pumpAndSettle();
    final currentTeam = tester.widget<Text>(
      find.byKey(const ValueKey('team-switcher-current-name')),
    );
    expect(currentTeam.data, '柳州团队');

    await tester.tap(find.byKey(const ValueKey('team-management-nav-3')));
    await tester.pumpAndSettle();
    expect(find.text('角色权限'), findsWidgets);
    expect(find.text('项目管理员'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('team-management-nav-5')));
    await tester.pumpAndSettle();
    expect(find.text('成员管理'), findsWidgets);
    expect(find.text('邀请成员'), findsOneWidget);

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'TMS商家'), findsNothing);
    expect(find.widgetWithText(MenuItemButton, 'TOS广告主'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, 'TOS店铺'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, '团队管理'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, 'TospinoMall'), findsNothing);
    final selectedTeamEntry = find.byKey(
      const ValueKey('console-app-option-2'),
    );
    expect(
      tester
          .widget<MenuItemButton>(selectedTeamEntry)
          .style
          ?.backgroundColor
          ?.resolve({}),
      Theme.of(tester.element(selectedTeamEntry)).colorScheme.primaryContainer,
    );
    expect(
      find.descendant(
        of: selectedTeamEntry,
        matching: find.byIcon(Icons.check_rounded),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('console-app-option-1')));
    await tester.pumpAndSettle();
    expect(find.text('TOS店铺 PC — 店铺中心'), findsOneWidget);
    expect(find.text('团队管理'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('可以创建任务并切换任务筛选', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(buildPage());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('business-nav-tasks')));
    await tester.pumpAndSettle();
    expect(find.text('任务（指派给我）'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '创建任务'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('task-title-field')),
      '核对加纳站点库存',
    );
    await tester.tap(find.widgetWithText(FilledButton, '创建任务').last);
    await tester.pumpAndSettle();

    expect(find.text('核对加纳站点库存'), findsOneWidget);
    expect(find.text('我创建的'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
