import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/console/team/management/team_management_page.dart';
import 'package:ruoqi_business_pc/console/workspace_store.dart';
import 'package:ruoqi_business_pc/main.dart';

void main() {
  testWidgets('团队管理原型支持项目、申请、审批、角色与设置联动', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = BusinessConsoleStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(accent: const Color(0xFF9333EA)),
        home: Scaffold(body: TeamManagementPage(consoleStore: store)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('我是店铺名称'), findsWidgets);
    await tester.tap(find.widgetWithText(FilledButton, '新项目'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '运营增长项目');
    await tester.tap(find.widgetWithText(FilledButton, '创建项目'));
    await tester.pumpAndSettle();
    expect(store.projectsFor(store.teams.first.id).first.name, '运营增长项目');
    expect(find.text('运营增长项目'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('team-management-nav-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '同意').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '同意'));
    await tester.pumpAndSettle();
    expect(store.applicationsFor(store.teams.first.id).first.status, '已同意');

    await tester.tap(find.byKey(const ValueKey('team-management-nav-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, '同意').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '同意'));
    await tester.pumpAndSettle();
    expect(store.approvalsFor(store.teams.first.id).first.status, '已同意');

    await tester.tap(find.byKey(const ValueKey('team-management-nav-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '创建角色'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, '增长运营');
    await tester.tap(find.widgetWithText(FilledButton, '创建角色').last);
    await tester.pumpAndSettle();
    expect(store.rolesFor(store.teams.first.id).first.name, '增长运营');

    await tester.tap(find.byKey(const ValueKey('team-management-nav-5')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '邀请成员'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('invite-member-email')),
      'new.member@example.com',
    );
    await tester.tap(find.widgetWithText(FilledButton, '发送邀请'));
    await tester.pumpAndSettle();
    expect(
      store.membersFor(store.teams.first.id).first.email,
      'new.member@example.com',
    );

    await tester.tap(find.byKey(const ValueKey('team-management-nav-6')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('team-settings-name')),
        matching: find.byType(TextField),
      ),
      '星云增长团队',
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存设置'));
    await tester.pumpAndSettle();
    expect(store.teams.first.name, '星云增长团队');
    expect(tester.takeException(), isNull);
  });

  testWidgets('工作台项目与应用设置跨页面切换后保持', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('AmieMall操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, '项目设置'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('project-settings-name')),
      'AmieMall Global',
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存设置'));
    await tester.pumpAndSettle();
    expect(find.text('AmieMall Global'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('business-nav-tasks')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-participation')));
    await tester.pumpAndSettle();
    expect(find.text('AmieMall Global'), findsOneWidget);

    await tester.tap(find.byTooltip('TOS广告主操作'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(PopupMenuItem<String>, '应用设置'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('business-app-settings-name')),
      'TOS广告主 Pro',
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存设置'));
    await tester.pumpAndSettle();
    expect(find.text('TOS广告主 Pro'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-profile')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-participation')));
    await tester.pumpAndSettle();
    expect(find.text('TOS广告主 Pro'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('业务端全部左侧菜单可打开且无布局异常', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final route in const [
      'workbench',
      'tasks',
      'activity',
      'team',
      'subscription',
      'billing',
      'localization',
      'keys',
      'mfa',
      'security',
      'qualification',
      'theme',
      'profile',
      'market',
    ]) {
      await tester.pumpWidget(
        BusinessApp(key: ValueKey(route), initialLocation: '/business/$route'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$route 页面不应出现布局异常');
    }
  });
}
