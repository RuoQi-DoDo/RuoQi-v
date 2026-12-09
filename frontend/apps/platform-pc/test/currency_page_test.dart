import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/system/basic_module/currency_page/index.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: const Scaffold(body: CurrencyBody()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('货币页提供筛选、批量操作和完整汇率列', (tester) async {
    await pumpPage(tester);

    expect(find.text('货币名称'), findsWidgets);
    expect(find.text('货币代码'), findsWidgets);
    expect(find.text('符号'), findsWidgets);
    expect(find.text('筛选字段'), findsNothing);
    expect(find.text('启用中'), findsWidgets);
    expect(find.text('已停用'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '添加'), findsOneWidget);
    for (final action in ['启用', '停用', '编辑', '删除']) {
      expect(find.widgetWithText(OutlinedButton, action), findsOneWidget);
    }

    for (final column in [
      '货币代码',
      '符号',
      '小数位',
      '汇率浮动',
      '网站汇率',
      '实时汇率',
      '基础货币',
      '状态',
      '操作',
    ]) {
      expect(find.text(column), findsWidgets, reason: '缺少货币列 $column');
    }
    expect(find.text('CNY'), findsOneWidget);
    expect(find.text('0.820000'), findsOneWidget);
    expect(find.textContaining('越南盾'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('货币状态筛选和新增汇率模式可切换', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('已停用'));
    await tester.pumpAndSettle();
    expect(find.textContaining('越南盾'), findsOneWidget);
    expect(find.textContaining('人民币'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, '添加'));
    await tester.pumpAndSettle();
    expect(find.text('添加'), findsWidgets);
    expect(find.text('名称'), findsWidgets);
    expect(find.text('代码'), findsWidgets);
    expect(find.text('符号'), findsWidgets);
    expect(find.text('小数位'), findsWidgets);
    expect(find.text('固定汇率'), findsOneWidget);
    expect(find.text('实时汇率'), findsWidgets);
    expect(find.widgetWithText(FilledButton, '创建'), findsOneWidget);

    await tester.tap(find.text('实时汇率').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('来自 Xe'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
