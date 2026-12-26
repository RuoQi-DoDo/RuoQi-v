import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/permissions_module/permission_management_page/index.dart';
import 'package:ruoqi_platform_pc/system/system_settings_dialog.dart';

void main() {
  Future<void> pumpBody(WidgetTester tester, Widget body) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: body),
      ),
    );
    await tester.pump();
  }

  testWidgets('权限页渲染角色列表、选项卡与矩阵，支持模块筛选', (tester) async {
    await pumpBody(tester, const PermissionsBody());

    // 标题 / 角色列表 / 系统范围选项卡
    expect(find.text('角色权限'), findsOneWidget);
    expect(find.text('Administrators'), findsOneWidget);
    expect(find.text('All Users'), findsOneWidget);
    expect(find.text('实施专员'), findsOneWidget);
    expect(find.text('工作台'), findsOneWidget);
    expect(find.text('团队管理'), findsOneWidget);
    expect(find.text('系统管理'), findsWidgets);
    expect(find.text('商业运营'), findsOneWidget);
    expect(find.text('WMS管理'), findsOneWidget);

    // 表格头与默认 系统管理 范围模块
    expect(find.text('一级菜单'), findsOneWidget);
    expect(find.text('二级菜单'), findsOneWidget);
    expect(find.text('页面名称'), findsOneWidget);
    expect(find.text('查看'), findsOneWidget);
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('用户列表'), findsWidgets);
    expect(find.text('客户列表'), findsNothing);
    expect(tester.takeException(), isNull);

    // 筛选到 用户管理 模块
    await tester.tap(find.widgetWithText(ChoiceChip, '用户管理'));
    await tester.pumpAndSettle();
    expect(find.text('用户列表'), findsWidgets);
    expect(find.text('操作日志'), findsNothing);

    // 回到所有权限
    await tester.tap(find.widgetWithText(ChoiceChip, '所有权限'));
    await tester.pumpAndSettle();
    expect(find.text('操作日志'), findsWidgets);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('切换工作台 / 团队管理 / 系统管理 / 商业运营 / WMS管理范围', (tester) async {
    await pumpBody(tester, const PermissionsBody());

    expect(find.text('用户列表'), findsWidgets);
    expect(find.text('客户列表'), findsNothing);

    await tester.tap(find.text('工作台'));
    await tester.pumpAndSettle();
    expect(find.text('工作台首页'), findsWidgets);
    expect(find.text('任务'), findsWidgets);
    expect(find.text('用户列表'), findsNothing);

    await tester.tap(find.text('团队管理'));
    await tester.pumpAndSettle();
    expect(find.text('团队列表'), findsWidgets);
    expect(find.text('成员管理'), findsWidgets);
    expect(find.text('工作台首页'), findsNothing);

    await tester.tap(find.text('商业运营'));
    await tester.pumpAndSettle();
    expect(find.text('客户列表'), findsWidgets);
    expect(find.text('应用列表'), findsWidgets);
    expect(find.text('资质列表'), findsWidgets);
    expect(find.text('用户列表'), findsNothing);
    expect(find.text('订阅列表'), findsWidgets);
    expect(find.text('订阅审核'), findsWidgets);
    expect(find.text('任务'), findsWidgets);
    expect(find.text('动态'), findsWidgets);
    expect(find.text('令牌列表'), findsWidgets);
    expect(find.text('令牌审核'), findsWidgets);
    expect(find.text('令牌规则'), findsWidgets);
    expect(find.text('客户规则'), findsWidgets);
    expect(find.text('订阅规则'), findsWidgets);
    expect(find.text('收款账单'), findsWidgets);
    expect(find.text('收款确认'), findsWidgets);
    expect(find.text('付款账单'), findsWidgets);
    expect(find.text('付款审核'), findsWidgets);
    expect(find.text('批量付款'), findsWidgets);
    expect(find.text('退款管理'), findsNothing);
    expect(find.text('客户余额'), findsWidgets);
    expect(find.text('客户余额流水'), findsWidgets);
    expect(find.text('余额调整'), findsWidgets);
    expect(find.text('客户卡包'), findsWidgets);
    expect(find.text('开票审核'), findsWidgets);
    expect(find.text('开票记录'), findsWidgets);
    expect(find.text('收款策略'), findsWidgets);
    expect(find.text('退款策略'), findsNothing);
    expect(find.text('付款策略'), findsWidgets);
    expect(find.text('开票策略'), findsWidgets);
    expect(find.text('资质规则'), findsWidgets);
    expect(find.text('应用入驻审核'), findsNothing);

    // 商业运营范围下按模块筛选
    await tester.tap(find.widgetWithText(ChoiceChip, '协作管理'));
    await tester.pumpAndSettle();
    expect(find.text('任务'), findsWidgets);
    expect(find.text('动态'), findsWidgets);
    expect(find.text('订阅列表'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '订阅与计费'));
    await tester.pumpAndSettle();
    expect(find.text('订阅列表'), findsWidgets);
    expect(find.text('订阅计费'), findsWidgets);
    expect(find.text('订阅审核'), findsWidgets);
    expect(find.text('变更审核'), findsWidgets);
    expect(find.text('退订审核'), findsWidgets);
    expect(find.text('应用入驻审核'), findsNothing);
    expect(find.text('应用列表'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '财务管理'));
    await tester.pumpAndSettle();
    expect(find.text('收款账单'), findsWidgets);
    expect(find.text('收款确认'), findsWidgets);
    expect(find.text('付款账单'), findsWidgets);
    expect(find.text('付款审核'), findsWidgets);
    expect(find.text('批量付款'), findsWidgets);
    expect(find.text('退款管理'), findsNothing);
    expect(find.text('客户余额'), findsWidgets);
    expect(find.text('客户余额流水'), findsWidgets);
    expect(find.text('余额调整'), findsWidgets);
    expect(find.text('客户卡包'), findsWidgets);
    expect(find.text('收款策略'), findsWidgets);
    expect(find.text('退款策略'), findsNothing);
    expect(find.text('付款策略'), findsWidgets);
    expect(find.text('开票审核'), findsNothing);
    expect(find.text('开票记录'), findsNothing);
    expect(find.text('开票策略'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '发票管理'));
    await tester.pumpAndSettle();
    expect(find.text('申请开票'), findsNothing);
    expect(find.text('开票审核'), findsWidgets);
    expect(find.text('开票记录'), findsWidgets);
    expect(find.text('开票策略'), findsWidgets);
    expect(find.text('收款账单'), findsNothing);
    expect(find.text('退款管理'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '客户管理'));
    await tester.pumpAndSettle();
    expect(find.text('客户列表'), findsWidgets);
    expect(find.text('订阅列表'), findsNothing);
    expect(find.text('订阅计费'), findsNothing);

    await tester.tap(find.text('WMS管理'));
    await tester.pumpAndSettle();
    expect(find.text('出库作业'), findsWidgets);
    expect(find.text('入库作业'), findsWidgets);
    expect(find.text('客户列表'), findsNothing);

    await tester.tap(find.text('系统管理').first);
    await tester.pumpAndSettle();
    expect(find.text('用户列表'), findsWidgets);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('修改权限出现提示，取消可还原', (tester) async {
    await pumpBody(tester, const PermissionsBody());
    expect(find.text('权限被修改'), findsNothing);

    // 取消第一行的 查看
    final viewCheckbox = find.byType(Checkbox).first;
    expect(tester.widget<Checkbox>(viewCheckbox).value, isTrue);
    await tester.tap(viewCheckbox);
    await tester.pumpAndSettle();
    expect(find.text('权限被修改'), findsOneWidget);
    expect(find.text('保存修改'), findsOneWidget);

    // 取消还原
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('权限被修改'), findsNothing);
    expect(tester.widget<Checkbox>(find.byType(Checkbox).first).value, isTrue);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('保存修改：确认弹窗后保存并清除提示', (tester) async {
    await pumpBody(tester, const PermissionsBody());

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(find.text('权限被修改'), findsOneWidget);

    await tester.tap(find.text('保存修改'));
    await tester.pumpAndSettle();
    expect(find.text('保存权限？'), findsOneWidget);
    expect(find.textContaining('将新增 0 个权限，取消 1 个权限'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '是'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('保存权限？'), findsNothing);
    expect(find.text('权限被修改'), findsNothing);
    expect(find.text('已保存 Administrators 的权限'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('系统管理弹窗中 权限 展示业务正文', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    SystemSettingsDialog.show(tester.element(find.byType(SizedBox)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('权限').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('角色权限'), findsOneWidget);
    expect(find.text('一级菜单'), findsOneWidget);
    expect(find.text('Administrators'), findsOneWidget);
    // 权限板块不受菜单页应用组导航影响，角色栏位于最左侧。
    expect(find.text('搜索菜单'), findsNothing);
    expect(find.text('应用组'), findsNothing);
    expect(find.text('保存权限'), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });
}
