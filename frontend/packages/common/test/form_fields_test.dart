import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('RuQiTextField 使用浮动标签并支持输入', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: RuQiTextField(
            controller: controller,
            label: '名称',
            isRequired: true,
            hintText: '请输入名称',
          ),
        ),
      ),
    );

    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(decorator.decoration.labelText, '* 名称');
    expect(
      decorator.decoration.floatingLabelBehavior,
      FloatingLabelBehavior.auto,
    );

    await tester.enterText(find.byType(TextField), 'RuoQi');
    expect(controller.text, 'RuoQi');
  });

  testWidgets('RuQiSelectField 支持浮动标签和选择', (tester) async {
    var value = 'A';
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => RuQiSelectField<String>(
              value: value,
              label: '版本',
              isRequired: true,
              options: const [
                RuQiSelectOption(value: 'A', label: '版本 A'),
                RuQiSelectOption(value: 'B', label: '版本 B'),
              ],
              onChanged: (next) {
                if (next != null) setState(() => value = next);
              },
            ),
          ),
        ),
      ),
    );

    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(decorator.decoration.labelText, '* 版本');
    await tester.tap(find.text('版本 A'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('版本 B').last);
    await tester.pumpAndSettle();
    expect(value, 'B');
    expect(find.text('版本 B'), findsOneWidget);
  });

  testWidgets('搜索框和筛选下拉支持浮动标签', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: Column(
            children: [
              RuQiSearchField(
                labelText: '名称',
                hintText: '请输入名称',
              ),
              RuQiFilterDropdown<String>(
                labelText: '筛选字段',
                value: '全部',
                items: const [
                  DropdownMenuItem(value: '全部', child: Text('全部')),
                ],
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );

    final decorators = tester
        .widgetList<InputDecorator>(find.byType(InputDecorator))
        .toList();
    expect(
      decorators.any((item) => item.decoration.labelText == '名称'),
      isTrue,
    );
    expect(
      decorators.any((item) => item.decoration.labelText == '筛选字段'),
      isTrue,
    );
  });
}
