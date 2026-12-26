import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/console/shell/platform_sidebar.dart';
import 'package:ruoqi_platform_pc/tenant/project_module/project_list_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/operations_console_dialog.dart';
import 'package:ruoqi_platform_pc/tenant/operations_sidebar.dart';

void main() {
  Future<void> openDialog(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    OperationsConsoleDialog.show(tester.element(find.byType(SizedBox)));
    await tester.pumpAndSettle();
  }

  // 判断文本是否绘制在可见页面区域（原型预览的 FittedBox 内）。
  bool inVisiblePage(WidgetTester tester, String label) {
    final fittedBoxes = find.byType(FittedBox).hitTestable().evaluate();
    if (fittedBoxes.isEmpty) {
      return false; // 业务静态页没有原型预览
    }
    final fittedBox = fittedBoxes.first.renderObject! as RenderBox;
    final pageRect = fittedBox.localToGlobal(Offset.zero) & fittedBox.size;
    for (final e in find.text(label).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.overlaps(pageRect.deflate(1))) {
        return true;
      }
    }
    return false;
  }

  Finder inSidebar(String label) => find.descendant(
    of: find.byType(OperationsSidebar),
    matching: find.text(label),
  );

  testWidgets('业务静态页打开不出现原型顶部菜单', (tester) async {
    await openDialog(tester);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(OperationsSidebar)).width, 208);
    expect(inVisiblePage(tester, 'IAM Operation Center'), isFalse);
    expect(inVisiblePage(tester, 'Personal Center'), isFalse);
    tester.view.reset();
  });

  testWidgets('商业运营侧栏宽度与平台主控制台一致', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: Row(
            children: [
              PlatformSidebar(
                selected: PlatformConsoleSection.workbench,
                onSelected: (_) {},
              ),
              OperationsSidebar(selectedId: '客户列表', onSelected: (_) {}),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final platformWidth = tester.getSize(find.byType(PlatformSidebar)).width;
    final operationsWidth = tester
        .getSize(find.byType(OperationsSidebar))
        .width;
    expect(operationsWidth, platformWidth);
    expect(operationsWidth, platformConsoleSidebarWidth);
  });

  testWidgets('商业运营侧栏隐藏滚动条但保留列表滚动', (tester) async {
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme().copyWith(platform: TargetPlatform.windows),
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: operationsSidebarWidth,
              height: 300,
              child: OperationsSidebar(selectedId: '客户列表', onSelected: (_) {}),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listView = find.byType(ListView);
    expect(
      find.byKey(const ValueKey('operations-sidebar-scroll')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(OperationsSidebar),
        matching: find.byType(Scrollbar),
      ),
      findsNothing,
    );

    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: listView, matching: find.byType(Scrollable)).first,
    );
    expect(scrollable.position.pixels, 0);
    await tester.drag(listView, const Offset(0, -220));
    await tester.pumpAndSettle();
    expect(scrollable.position.pixels, greaterThan(0));
  });

  testWidgets('左侧菜单为可展开树形，板块可展开/折叠', (tester) async {
    await openDialog(tester);

    // 当前选中页所在板块（客户）默认展开
    expect(find.text('客户列表').hitTestable(), findsWidgets);
    expect(find.text('开户审核').hitTestable(), findsWidgets);

    // 折叠 客户 板块：页面项隐藏
    await tester.tap(find.text('客户管理').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('客户列表').hitTestable(), findsNothing);
    expect(find.text('开户审核').hitTestable(), findsNothing);

    // 再次点击展开：页面项恢复可见
    await tester.tap(find.text('客户管理').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('客户列表').hitTestable(), findsWidgets);
    expect(find.text('开户审核').hitTestable(), findsWidgets);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('财务管理按客户资金和外部收支分组展示', (tester) async {
    await openDialog(tester);

    await tester.tap(inSidebar('财务管理').first);
    await tester.pumpAndSettle();
    expect(inSidebar('客户资金'), findsOneWidget);
    expect(inSidebar('客户余额'), findsOneWidget);
    expect(inSidebar('客户余额流水'), findsOneWidget);
    expect(inSidebar('余额调整'), findsOneWidget);
    expect(inSidebar('外部收支'), findsOneWidget);
    expect(inSidebar('客户卡包'), findsNothing);

    await tester.tap(inSidebar('外部收支').first);
    await tester.pumpAndSettle();
    expect(inSidebar('客户卡包'), findsOneWidget);
    expect(inSidebar('收款确认'), findsOneWidget);
    expect(inSidebar('收款账单'), findsOneWidget);
    expect(inSidebar('付款审核'), findsOneWidget);
    expect(inSidebar('批量付款'), findsOneWidget);
    expect(inSidebar('付款账单'), findsOneWidget);
    expect(inSidebar('收款策略'), findsOneWidget);
    expect(inSidebar('付款策略'), findsOneWidget);
    expect(find.text('客户余额流水'), findsWidgets);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('展开新板块时保留其它已展开板块', (tester) async {
    await openDialog(tester);

    await tester.tap(inSidebar('订阅与计费').first);
    await tester.pumpAndSettle();
    await tester.tap(inSidebar('应用管理').first);
    await tester.pumpAndSettle();

    expect(inSidebar('客户列表'), findsOneWidget);
    expect(inSidebar('开户审核'), findsOneWidget);
    expect(inSidebar('订阅列表'), findsOneWidget);
    expect(inSidebar('订阅计费'), findsOneWidget);
    expect(inSidebar('订阅审核'), findsOneWidget);
    expect(inSidebar('变更审核'), findsOneWidget);
    expect(inSidebar('退订审核'), findsOneWidget);
    expect(inSidebar('应用入驻审核'), findsNothing);
    expect(inSidebar('应用列表'), findsOneWidget);
    expect(inSidebar('应用规则'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('商业运营规则菜单在对应板块下完整展示', (tester) async {
    await openDialog(tester);

    expect(inSidebar('客户规则'), findsOneWidget);
    await tester.tap(inSidebar('客户管理').first);
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('订阅与计费').first);
    await tester.pumpAndSettle();
    expect(inSidebar('订阅规则'), findsOneWidget);
    await tester.tap(inSidebar('订阅与计费').first);
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('团队空间').first);
    await tester.pumpAndSettle();
    expect(inSidebar('团队规则'), findsOneWidget);
    await tester.tap(inSidebar('团队空间').first);
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('应用管理').first);
    await tester.pumpAndSettle();
    expect(inSidebar('应用规则'), findsOneWidget);
    await tester.tap(inSidebar('应用管理').first);
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('资质管理').first);
    await tester.pumpAndSettle();
    expect(inSidebar('资质规则'), findsOneWidget);
    await tester.tap(inSidebar('资质管理').first);
    await tester.pumpAndSettle();

    await tester.tap(inSidebar('密钥管理').first);
    await tester.pumpAndSettle();
    expect(inSidebar('令牌列表'), findsOneWidget);
    expect(inSidebar('令牌审核'), findsOneWidget);
    expect(inSidebar('令牌规则'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('协作分组任务与动态使用共享状态并即时联动', (tester) async {
    await openDialog(tester);

    await tester.tap(inSidebar('协作管理').first);
    await tester.pumpAndSettle();
    expect(inSidebar('任务'), findsOneWidget);
    expect(inSidebar('动态'), findsOneWidget);
    expect(find.text('租户任务'), findsOneWidget);
    expect(find.text('全部租户任务'), findsOneWidget);
    expect(find.text('蓝海贸易有限公司'), findsWidgets);
    expect(find.text('恒信金融服务有限公司'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('tenant-task-distribute')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('tenant-task-distribute-title')),
      '补充蓝海仓储盘点说明',
    );
    await tester.enterText(
      find.byKey(const ValueKey('tenant-task-distribute-description')),
      '汇总本周盘点差异并提交处理方案。',
    );
    await tester.tap(
      find.byKey(const ValueKey('tenant-task-distribute-tenant')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('蓝海贸易有限公司').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('tenant-task-distribute-confirm')),
    );
    await tester.pumpAndSettle();
    expect(find.text('补充蓝海仓储盘点说明'), findsOneWidget);
    expect(find.text('任务已分发给 蓝海贸易有限公司'), findsWidgets);

    await tester.tap(inSidebar('动态').first);
    await tester.pumpAndSettle();
    expect(find.text('全租户动态'), findsOneWidget);
    expect(find.text('蓝海贸易有限公司 · 向租户分发任务「补充蓝海仓储盘点说明」'), findsOneWidget);
    expect(find.text('恒信金融服务有限公司 · 企业资质材料已更新'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('应用列表在窄内容区保持单行并可横向滚动', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(
          body: Row(
            children: const [
              SizedBox(
                width: 560,
                child: ConsoleContentTheme(child: ProjectListBody()),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final companySize = tester.getSize(find.text('星云科技有限公司').first);
    expect(companySize.height, lessThan(30));
    expect(companySize.width, greaterThan(60));
    expect(find.text('运行中'), findsWidgets);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('变更审核的通过/拒绝/查看分别打开对应状态弹窗', (tester) async {
    await openDialog(tester);

    // 展开 订阅与计费 板块并打开 变更审核 主页面
    await tester.tap(find.text('订阅与计费').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('变更审核').hitTestable().first);
    await tester.pumpAndSettle();

    // 查看 → 审核详情
    await tester.tap(find.text('查看').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('审核结果：'), findsWidgets);
    expect(find.text('原因/说明(必)：'), findsNothing);
    await tester.tap(find.byIcon(Icons.close).hitTestable().first);
    await tester.pumpAndSettle();

    // 通过 → 审核（原因/说明 选填）
    await tester.tap(find.text('通过').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('原因/说明(选)：'), findsWidgets);
    expect(find.text('原因/说明(必)：'), findsNothing);
    // 小弹窗模式：尺寸贴合内容（700×600），内容自带 审核 标题，不再重复标题条
    expect(find.text('审核'), findsNothing);
    expect(find.text('审核\n'), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (w) => w is SizedBox && w.width == 700 && w.height == 600,
      ),
      findsWidgets,
    );
    await tester.tap(find.byIcon(Icons.close).hitTestable().first);
    await tester.pumpAndSettle();

    // 拒绝 → 审核（原因/说明 必填）
    await tester.tap(find.text('拒绝').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('原因/说明(必)：'), findsWidgets);
    expect(find.text('原因/说明(选)：'), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });
}
