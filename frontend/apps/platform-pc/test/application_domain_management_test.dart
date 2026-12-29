import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/system/system_settings_dialog.dart';

void main() {
  Future<void> openDialog(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    SystemSettingsDialog.show(tester.element(find.byType(SizedBox)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('应用域').hitTestable().first);
    await tester.pumpAndSettle();
  }

  testWidgets('应用域列表展示所有域及 WMS 下的三个入口', (tester) async {
    addTearDown(tester.view.reset);
    await openDialog(tester);

    expect(find.text('域列表'), findsOneWidget);
    expect(find.text('门户与端'), findsOneWidget);
    expect(find.text('应用市场'), findsNWidgets(2));
    expect(find.text('应用域'), findsWidgets);
    expect(find.text('租户域'), findsOneWidget);
    expect(find.text('仓储域'), findsOneWidget);
    expect(find.text('电商域'), findsOneWidget);
    expect(find.text('运输域'), findsOneWidget);
    expect(find.text('企业协同域'), findsOneWidget);
    expect(find.text('平台域'), findsOneWidget);

    expect(find.text('租户工作台'), findsOneWidget);
    expect(find.text('商业运营'), findsOneWidget);
    expect(find.text('wms'), findsOneWidget);
    expect(find.text('WMS 管理后台'), findsOneWidget);
    expect(find.text('WMS 货主后台'), findsOneWidget);
    expect(find.text('WMS-PDA'), findsOneWidget);
    expect(find.text('可订阅'), findsNWidgets(4));
    expect(find.text('不可发布'), findsNWidgets(2));
    expect(find.text('已发布'), findsNWidgets(4));
    expect(find.text('TospinoMall'), findsOneWidget);
    expect(find.text('TosWMS'), findsOneWidget);
    expect(find.text('TosERP'), findsOneWidget);
    expect(find.text('Tos 快递'), findsOneWidget);
    expect(find.text('可访问'), findsNWidgets(5));
    expect(find.text('仅平台访问'), findsOneWidget);
    expect(find.text('基础常驻'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('门户与端按应用域展示访问边界和客户端类型', (tester) async {
    addTearDown(tester.view.reset);
    await openDialog(tester);

    await tester.tap(find.text('门户与端').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('WMS 管理后台'), findsOneWidget);
    expect(find.text('WMS 货主后台'), findsOneWidget);
    expect(find.text('WMS-PDA'), findsOneWidget);
    expect(find.text('wms_admin'), findsOneWidget);
    expect(find.text('wms_owner'), findsOneWidget);
    expect(find.text('wms_pda'), findsOneWidget);
    expect(find.text('PDA'), findsOneWidget);
    expect(find.text('团队端'), findsNWidgets(7));
    expect(find.text('会员端'), findsOneWidget);
    expect(find.text('平台管理'), findsNWidgets(2));
    expect(find.text('系统管理'), findsOneWidget);
    expect(find.text('租户工作台'), findsOneWidget);
    expect(find.text('商业运营'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(
          const ValueKey('portal-actions-platform-platform_admin'),
        ),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('编辑'), findsOneWidget);
    expect(find.text('停用'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('应用市场页内可进入市场规则子视图', (tester) async {
    addTearDown(tester.view.reset);
    await openDialog(tester);

    await tester.tap(find.text('应用市场').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('市场商品列表'), findsOneWidget);
    expect(find.text('来源应用域'), findsWidgets);
    expect(find.text('TosWMS'), findsOneWidget);
    expect(find.text('仓储域'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('market-open-rules')));
    await tester.pumpAndSettle();
    expect(find.text('市场商品必须关联应用域'), findsOneWidget);
    expect(find.text('仅允许启用中的应用域上架'), findsOneWidget);
    expect(find.text('返回应用市场'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('market-rules-back')));
    await tester.pumpAndSettle();
    expect(find.text('市场商品列表'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('平台域是系统基础，只允许平台用户访问且不能停用', (tester) async {
    addTearDown(tester.view.reset);
    await openDialog(tester);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('domain-actions-platform')),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('编辑展示信息'), findsOneWidget);
    await tester.tap(find.text('编辑展示信息').hitTestable());
    await tester.pumpAndSettle();

    expect(find.textContaining('不能停用或删除'), findsWidgets);
    expect(find.text('平台内部域'), findsWidgets);
    expect(find.text('基础常驻'), findsWidgets);
    expect(find.text('仅平台用户访问'), findsOneWidget);
    expect(find.text('允许租户访问'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('可从应用域下钻到门户并可停用门户', (tester) async {
    addTearDown(tester.view.reset);
    await openDialog(tester);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('domain-actions-wms')),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('查看门户 / 端').hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('管理应用域下的门户入口、访问边界和客户端类型。'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('portal-actions-wms-wms_pda')),
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('停用').hitTestable());
    await tester.pumpAndSettle();

    expect(find.text('已停用'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
