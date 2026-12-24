import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/console/qualification/qualification_page.dart';
import 'package:ruoqi_business_pc/console/workspace_store.dart';

void main() {
  testWidgets('资质管理展示平台关联应用并响应状态变更', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final qualificationStore = QualificationStore(
      initialQualifications: initialCustomerQualifications,
      initialLinks: initialQualificationApplicationLinks,
    );
    final store = BusinessConsoleStore(qualificationStore: qualificationStore);
    addTearDown(() {
      store.dispose();
      qualificationStore.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: QualificationPage(consoleStore: store)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('关联应用 4 个'), findsOneWidget);
    expect(find.text('订阅申请 4 条'), findsOneWidget);
    expect(find.textContaining('关联应用：官网门户'), findsOneWidget);
    expect(find.textContaining('关联应用：商城小程序'), findsOneWidget);
    expect(find.textContaining('订阅申请：TosERP（待审核）'), findsOneWidget);

    final growthRow = find.byKey(
      const ValueKey('qualification-record-Q-2026-0001'),
    );
    await tester.tap(growthRow);
    await tester.pumpAndSettle();
    expect(find.text('官网门户'), findsOneWidget);
    expect(find.text('星云科技有限公司 · 运行中'), findsOneWidget);
    expect(find.text('TosERP'), findsOneWidget);
    expect(find.textContaining('tos-erp-growth-partner · 待审核'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '关闭'));
    await tester.pumpAndSettle();

    qualificationStore.updateStatus('Q-2026-0002', '审核通过');
    await tester.pumpAndSettle();
    final accraRow = find.byKey(
      const ValueKey('qualification-record-Q-2026-0002'),
    );
    expect(
      find.descendant(of: accraRow, matching: find.text('审核通过')),
      findsOneWidget,
    );

    qualificationStore.renameApplication('APP-0001', '官网门户 Pro');
    await tester.pumpAndSettle();
    expect(find.textContaining('关联应用：官网门户 Pro'), findsOneWidget);

    store.submitApplication(
      const BusinessApplicationDraft(
        appId: 'tos-express',
        appName: 'Tos 快递',
        entryName: 'growth-partner-express',
        cooperationIdentity: '合作伙伴',
        qualificationId: 'Q-2026-0001',
        companyName: 'Growth Partner Ltd.',
        registrationNumber: 'GP-2026-0088',
        contactName: 'Alex Mensah',
        contactEmail: 'alex@partner.com',
        contactPhone: '+233 20 000 0000',
        appFields: {'配送区域': 'Greater Accra'},
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('订阅申请 5 条'), findsOneWidget);
    expect(find.textContaining('订阅申请：Tos 快递（待审核）、TosERP（待审核）'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
