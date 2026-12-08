import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/console/account/pages/tasks_page.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: const Scaffold(body: TasksPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('任务页支持视图导航、详情评论、编辑与删除确认', (tester) async {
    await pumpPage(tester);

    for (final label in ['任务（指派给我）', '我创建的', '全部任务', '创建任务']) {
      expect(find.text(label), findsOneWidget, reason: '应有 $label');
    }
    for (final label in [
      '任务标题',
      '状态',
      '创建者',
      '创建时间',
      '指派给',
      '状态变更时间',
      '关联项目',
      '操作',
    ]) {
      expect(find.text(label), findsOneWidget, reason: '表头应有 $label');
    }
    expect(find.text('核对加纳站点商品信息'), findsOneWidget);

    await tester.tap(find.text('核对加纳站点商品信息'));
    await tester.pumpAndSettle();
    expect(find.text('任务描述'), findsOneWidget);
    expect(find.text('截止时间'), findsOneWidget);
    expect(find.text('关联团队'), findsOneWidget);
    expect(find.text('关联项目'), findsOneWidget);
    expect(find.text('任务活动'), findsOneWidget);

    final commentField = find.byKey(const ValueKey('task-comment-field'));
    await tester.ensureVisible(commentField);
    await tester.enterText(commentField, '价格和库存已复核完成。');
    await tester.tap(find.byTooltip('发布评论'));
    await tester.pumpAndSettle();
    expect(find.text('价格和库存已复核完成。'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('task-detail-edit')));
    await tester.pumpAndSettle();
    final titleField = find.byKey(const ValueKey('task-title-field'));
    await tester.enterText(titleField, '核对加纳站点商品信息（已完成）');
    final saveButton = find.widgetWithText(FilledButton, '保存');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.text('核对加纳站点商品信息（已完成）'), findsOneWidget);

    await tester.tap(find.text('返回任务列表'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('任务操作').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除任务'));
    await tester.pumpAndSettle();
    expect(find.text('删除后不可恢复，你确定要删除此任务吗？'), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('核对加纳站点商品信息（已完成）'), findsOneWidget);
  });
}
