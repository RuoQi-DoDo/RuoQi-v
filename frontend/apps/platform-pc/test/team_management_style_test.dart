import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/console/team/management/team_management_page.dart';
import 'package:ruoqi_platform_pc/console/team/management/team_management_sidebar.dart';

void main() {
  testWidgets('团队管理侧栏沿用控制台尺寸和选中样式', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: const Scaffold(body: TeamManagementPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(TeamManagementSidebar)).width, 208);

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
  });
}
