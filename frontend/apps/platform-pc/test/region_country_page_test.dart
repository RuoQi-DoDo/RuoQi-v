import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/system/basic_module/region_country_page/index.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: const Scaffold(body: RegionCountryBody()),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('地区与国家页提供筛选、批量操作和完整资料列', (tester) async {
    await pumpPage(tester);

    expect(find.text('地区&国际名称'), findsOneWidget);
    expect(find.text('字母/数字代码'), findsWidgets);
    expect(find.text('国际域名'), findsWidgets);
    expect(find.text('筛选字段'), findsNothing);
    expect(find.text('启用中'), findsOneWidget);
    expect(find.text('已停用'), findsOneWidget);
    expect(find.text('添加'), findsWidgets);
    for (final action in ['启用', '停用', '编辑', '删除']) {
      expect(find.widgetWithText(OutlinedButton, action), findsOneWidget);
    }

    for (final column in [
      '地区&国家简称(i18n)',
      '本地化代码',
      '本地化名称',
      '两字母',
      '三字母',
      '数字代码',
      '国际冠码',
      '国际电话区',
      '国际邮编',
      '国际域名',
      '大洲代码',
      '坐标文件',
    ]) {
      expect(find.text(column), findsWidgets, reason: '缺少列 $column');
    }

    expect(find.text('中国'), findsWidgets);
    expect(find.text('zh-CN'), findsOneWidget);
    expect(find.text('CHN'), findsOneWidget);
    expect(find.text('999001'), findsOneWidget);
    expect(find.text('.cn'), findsOneWidget);
    expect(find.text('上传文件'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('状态筛选切换启用与停用记录', (tester) async {
    await pumpPage(tester);

    expect(find.text('美国'), findsNothing);
    await tester.tap(find.text('已停用'));
    await tester.pumpAndSettle();
    expect(find.text('美国'), findsOneWidget);
    expect(find.text('俄罗斯'), findsOneWidget);
    expect(find.text('中国'), findsNothing);

    await tester.tap(find.text('启用中'));
    await tester.pumpAndSettle();
    expect(find.text('中国'), findsWidgets);
    expect(find.text('美国'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('添加与编辑使用完整地区资料弹窗', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.widgetWithText(FilledButton, '添加'));
    await tester.pumpAndSettle();
    expect(find.text('添加'), findsWidgets);
    for (final field in [
      '* 地区&国家名称',
      '* 本地语言：地区&国家名称',
      '* 两字母代码',
      '* 三字母代码',
      '* 数字代码',
      '* 国际冠码',
      '* 国际电话区号',
      '* 国际邮编',
      '* 国际域名缩写',
      '* 大洲代码',
    ]) {
      expect(find.text(field), findsOneWidget, reason: '添加弹窗缺少 $field');
    }
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Checkbox).at(1));
    await tester.tap(find.widgetWithText(OutlinedButton, '编辑'));
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsWidgets);
    expect(find.text('最后编辑'), findsOneWidget);
    expect(find.text('创建'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('停用与重新激活提供确认和激活校验', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.byType(Checkbox).at(1));
    await tester.tap(find.widgetWithText(OutlinedButton, '停用'));
    await tester.pumpAndSettle();
    expect(find.text('停用 中国 地区？'), findsOneWidget);
    expect(find.textContaining('将不能被使用'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '停用'));
    await tester.pumpAndSettle();
    expect(find.text('中国'), findsNothing);

    await tester.tap(find.text('已停用'));
    await tester.pumpAndSettle();
    expect(find.text('中国'), findsWidgets);
    await tester.tap(find.byType(Checkbox).at(1));
    await tester.tap(find.widgetWithText(OutlinedButton, '启用'));
    await tester.pumpAndSettle();
    expect(find.text('重新激活 中国？'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '重新激活'));
    await tester.pumpAndSettle();
    expect(find.text('激活成功'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '我知道了'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('行操作可进入行政区域管理', (tester) async {
    await pumpPage(tester);

    await tester.drag(
      find.byKey(const ValueKey('region-table-horizontal-scroll')),
      const Offset(-1600, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.more_horiz).first);
    await tester.pumpAndSettle();
    expect(find.text('行政区域'), findsOneWidget);
    await tester.tap(find.text('行政区域'));
    await tester.pumpAndSettle();

    expect(find.text('您当前所在位置：国家&地区 > 行政区域'), findsOneWidget);
    expect(find.text('广东省'), findsOneWidget);
    expect(find.text('广州市'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('导入地区作为地区页面的子视图', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, '导入地区'));
    await tester.pumpAndSettle();
    expect(find.text('您当前所在位置：地区&国家 > 导入地区'), findsOneWidget);
    expect(find.text('下载系统模板'), findsOneWidget);
    expect(find.text('确认导入'), findsOneWidget);

    await tester.tap(find.byTooltip('返回地区&国家'));
    await tester.pumpAndSettle();
    expect(find.text('地区&国际名称'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
