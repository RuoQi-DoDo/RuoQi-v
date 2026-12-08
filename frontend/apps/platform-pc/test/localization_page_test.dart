import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/console/account/pages/localization_page.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: const Scaffold(body: LocalizationPage()),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> select(
    WidgetTester tester,
    Key dropdownKey,
    String option,
  ) async {
    await tester.tap(find.byKey(dropdownKey));
    await tester.pumpAndSettle();
    await tester.tap(find.text(option).last);
    await tester.pumpAndSettle();
  }

  testWidgets('本土化页面支持语言、地区、日期时间和数字格式设置', (tester) async {
    await pumpPage(tester);

    for (final label in [
      '默认语言',
      '日期和时间',
      '时区',
      '一周的第一天',
      '日期样式',
      '时间格式',
      '数字分隔器',
    ]) {
      expect(find.text(label), findsOneWidget, reason: '应展示 $label');
    }
    expect(find.text('用户单独设置的默认语言。'), findsOneWidget);
    expect(find.text('这将影响数据的展示。'), findsOneWidget);
    expect(find.text('简体中文'), findsOneWidget);
    expect(find.text('UTC +00:00'), findsOneWidget);
    expect(find.text('星期日'), findsOneWidget);
    expect(find.text('07-01-2018'), findsOneWidget);
    expect(find.text('HH:mm'), findsOneWidget);
    expect(find.text('100000.00'), findsOneWidget);

    await select(tester, const ValueKey('localization-language'), 'English');
    expect(find.text('English'), findsOneWidget);

    await select(tester, const ValueKey('localization-timezone'), 'UTC +08:00');
    expect(find.text('UTC +08:00'), findsOneWidget);

    await select(tester, const ValueKey('localization-week-start'), '星期一');
    expect(find.text('星期一'), findsOneWidget);

    await select(
      tester,
      const ValueKey('localization-date-style'),
      'YYYY(n)-M(n)-D(n)D(n)',
    );
    expect(find.text('2018-01-07'), findsOneWidget);

    final timeModeGroup = find.byKey(
      const ValueKey('localization-time-mode-group'),
    );
    expect(tester.widget<RadioGroup<int>>(timeModeGroup).groupValue, 24);
    await tester.tap(find.byKey(const ValueKey('localization-time-mode-12')));
    await tester.pumpAndSettle();
    expect(tester.widget<RadioGroup<int>>(timeModeGroup).groupValue, 12);

    await select(
      tester,
      const ValueKey('localization-time-pattern'),
      'HH:mm:ss',
    );
    expect(find.text('HH:mm:ss'), findsOneWidget);

    await select(
      tester,
      const ValueKey('localization-number-separator'),
      '100,000.00',
    );
    expect(find.text('100,000.00'), findsOneWidget);

    await tester.tap(find.text('保存设置'));
    await tester.pumpAndSettle();
    expect(find.text('本土化设置已保存：2018-01-07'), findsOneWidget);
  });
}
