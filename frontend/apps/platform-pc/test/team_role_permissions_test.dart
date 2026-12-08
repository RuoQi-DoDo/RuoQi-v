import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/tenant/operations_console_dialog.dart';
import 'package:ruoqi_platform_pc/tenant/operations_sidebar.dart';
import 'package:ruoqi_platform_pc/tenant/team_space_module/role_permissions_page/index.dart';

void main() {
  Future<void> pumpBody(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1500, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: const Scaffold(body: TeamRolePermissionsBody()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder inSidebar(String label) => find.descendant(
    of: find.byType(OperationsSidebar),
    matching: find.text(label),
  );

  testWidgets('展示租户团队的订阅应用、多个角色和唯一所有者', (tester) async {
    await pumpBody(tester);

    expect(find.text('角色权限'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-filter-summary')), findsOneWidget);
    expect(find.text('订阅实例'), findsWidgets);
    expect(find.text('4 个'), findsOneWidget);
    expect(find.text('角色（5）'), findsOneWidget);
    expect(find.text('所有者'), findsOneWidget);
    expect(find.text('唯一所有者'), findsOneWidget);
    expect(find.textContaining('每个团队仅允许一名所有者'), findsOneWidget);
    expect(find.text('星云旗舰店'), findsOneWidget);
    expect(find.textContaining('星云海外店'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'RuoQi 商城 · 星云旗舰店'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'RuoQi 商城 · 星云海外店'), findsOneWidget);
    final overseasTab = find.widgetWithText(ChoiceChip, 'RuoQi 商城 · 星云海外店');
    expect(tester.widget<ChoiceChip>(overseasTab).selected, isFalse);
    await tester.tap(overseasTab);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(overseasTab).selected, isTrue);
    expect(find.text('店铺'), findsOneWidget);

    for (final application in ['RuoQi 商城', 'RuoQi WMS', 'RuoQi TMS']) {
      expect(find.textContaining(application), findsWidgets);
    }

    await tester.tap(find.text('管理员'));
    await tester.pumpAndSettle();
    expect(find.text('管理员 · 应用权限'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('切换租户后只展示该租户所属团队的数据', (tester) async {
    await pumpBody(tester);

    final tenantSearch = find.byKey(const ValueKey('tenant-星云科技有限公司'));
    await tester.tap(tenantSearch);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: tenantSearch, matching: find.byType(TextField)),
      '蓝海',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('蓝海贸易有限公司').last);
    await tester.pumpAndSettle();

    expect(find.text('蓝海仓储团队'), findsWidgets);
    expect(find.widgetWithText(ChoiceChip, 'RuoQi WMS · 蓝海主仓'), findsOneWidget);
    expect(
      find.widgetWithText(ChoiceChip, 'RuoQi WMS · 蓝海保税仓'),
      findsOneWidget,
    );
    expect(find.text('王强'), findsOneWidget);
    expect(find.text('星云研发团队'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('订阅实例超过六个时改为可搜索的单选下拉框', (tester) async {
    await pumpBody(tester);

    final teamSearch = find.byKey(const ValueKey('team-星云科技有限公司-星云研发团队'));
    await tester.tap(teamSearch);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: teamSearch, matching: find.byType(TextField)),
      '运营',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('星云运营团队').last);
    await tester.pumpAndSettle();

    final search = find.byKey(const ValueKey('subscription-search-0-7'));
    expect(search, findsOneWidget);
    expect(find.byKey(const ValueKey('subscription-tab-0')), findsNothing);
    expect(find.text('RuoQi 商城 · 星云精选店'), findsOneWidget);

    await tester.tap(search);
    await tester.pumpAndSettle();
    final searchInput = find.descendant(
      of: search,
      matching: find.byType(TextField),
    );
    await tester.enterText(searchInput, '华南');
    await tester.pumpAndSettle();
    expect(find.text('RuoQi TMS · 星云华南线路'), findsOneWidget);
    await tester.tap(find.text('RuoQi TMS · 星云华南线路'));
    await tester.pumpAndSettle();
    expect(find.text('星云华南线路'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('运营后台团队空间提供角色权限入口', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    OperationsConsoleDialog.show(tester.element(find.byType(SizedBox)));
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('团队空间'));
    await tester.pumpAndSettle();
    expect(inSidebar('角色权限'), findsOneWidget);

    await tester.tap(inSidebar('角色权限'));
    await tester.pumpAndSettle();
    expect(find.text('团队所有者'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'RuoQi 商城 · 星云旗舰店'), findsOneWidget);
    expect(find.text('唯一所有者'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
