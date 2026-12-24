import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/console/review/qualification_review_page.dart';
import 'package:ruoqi_platform_pc/console/review/review_store.dart';
import 'package:ruoqi_platform_pc/console/shell/platform_sidebar.dart';
import 'package:ruoqi_platform_pc/main.dart';
import 'package:ruoqi_platform_pc/tenant/operations_sidebar.dart';

void main() {
  testWidgets('订阅审核入口位于订阅与计费板块', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('资质审核'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('资质列表'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('订阅审核'),
      ),
      findsNothing,
    );

    await tester.tap(find.text('商业运营').first);
    await tester.pumpAndSettle();
    expect(find.byType(OperationsSidebar), findsOneWidget);
    expect(find.text('资质管理'), findsOneWidget);
    expect(find.text('应用入驻审核'), findsNothing);

    await tester.tap(find.text('订阅与计费').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('订阅审核').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('订阅审核'), findsWidgets);
    expect(find.text('订阅审核列表'), findsOneWidget);
    expect(find.text('应用入驻审核'), findsNothing);

    await tester.tap(find.text('资质管理').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('企业资质列表'), findsOneWidget);

    await tester.tap(find.text('资质审核').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('企业资质审核列表'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('资质列表支持状态筛选和只读查看', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/tenant/qualification-list'),
    );
    await tester.pumpAndSettle();

    expect(find.text('资质列表'), findsWidgets);
    expect(find.text('企业资质列表'), findsOneWidget);
    expect(find.text('Growth Partner Ltd.'), findsOneWidget);
    expect(find.text('Accra Growth Partner Ltd.'), findsOneWidget);
    expect(find.text('资质总数'), findsOneWidget);
    expect(find.text('有效资质'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('qualification-status-filter-审核通过')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0001')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0002')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0001')),
    );
    await tester.pumpAndSettle();
    expect(find.text('企业资质 · Q-2026-0001 · GP-2026-0088'), findsOneWidget);
    expect(find.text('返回资质列表'), findsOneWidget);
    expect(find.byKey(const ValueKey('qualification-approve')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('旧应用入驻审核地址兼容跳转到订阅审核', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/tenant/application-review'),
    );
    await tester.pumpAndSettle();

    expect(find.text('订阅审核'), findsWidgets);
    expect(find.text('订阅审核列表'), findsOneWidget);
    expect(find.text('应用入驻审核'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('平台侧支持资质审核筛选与通过审核', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(
        initialLocation: '/platform/tenant/qualification-review',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('商业运营'), findsOneWidget);
    expect(find.byType(OperationsSidebar), findsOneWidget);
    expect(find.text('资质审核'), findsWidgets);
    expect(find.text('企业资质审核列表'), findsOneWidget);
    expect(find.text('Growth Partner Ltd.'), findsOneWidget);
    expect(find.text('Accra Growth Partner Ltd.'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('qualification-status-filter-审核中')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0002')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0001')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0002')),
    );
    await tester.pumpAndSettle();
    expect(find.text('企业资质审核 · Q-2026-0002 · GH-ACC-2026-019'), findsOneWidget);
    expect(find.text('法定代表人证件'), findsOneWidget);
    expect(find.text('审核材料'), findsOneWidget);
    expect(find.text('关联客户应用'), findsOneWidget);
    expect(find.text('商城小程序'), findsOneWidget);
    expect(find.text('蓝海贸易有限公司 · 运行中'), findsOneWidget);

    final approveButton = find.byKey(const ValueKey('qualification-approve'));
    await tester.ensureVisible(approveButton);
    await tester.pumpAndSettle();
    await tester.tap(approveButton);
    await tester.pumpAndSettle();

    expect(find.text('已通过 Accra Growth Partner Ltd. 的资质审核'), findsOneWidget);
    expect(find.text('企业资质审核列表'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0002')),
      findsNothing,
      reason: '当前仍筛选审核中，通过后应移出列表',
    );

    await tester.tap(find.text('应用管理').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('客户应用'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('project-list-row-APP-0002')),
        matching: find.text('Accra Growth Partner Ltd. · 审核通过'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('不同应用的订阅申请可分别筛选并完成两级审核', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(
        initialLocation: '/platform/tenant/subscription-open-audit',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('商业运营'), findsOneWidget);
    expect(find.byType(OperationsSidebar), findsOneWidget);
    expect(find.text('订阅审核'), findsWidgets);
    expect(find.text('订阅审核列表'), findsOneWidget);
    expect(find.text('应用入驻审核'), findsNothing);
    expect(
      find.byKey(
        const ValueKey('subscription-open-audit-app-filter-TospinoMall'),
      ),
      findsNothing,
    );
    for (final app in ['TosWMS', 'TosERP', 'Tos 快递']) {
      expect(
        find.byKey(ValueKey('subscription-open-audit-app-filter-$app')),
        findsOneWidget,
      );
    }

    await tester.tap(
      find.byKey(const ValueKey('subscription-open-audit-app-filter-TosWMS')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('subscription-open-audit-row-APP-2026-0002')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('subscription-open-audit-row-APP-2026-0001')),
      findsNothing,
    );

    await tester.tap(
      find.byKey(const ValueKey('subscription-open-audit-row-APP-2026-0002')),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('TosWMS · accra-growth-wms · APP-2026-0002'),
      findsOneWidget,
    );
    expect(find.text('应用与申请信息'), findsOneWidget);
    expect(find.text('仓储面积'), findsOneWidget);
    expect(find.text('1,200㎡'), findsOneWidget);
    expect(find.text('通过资料审核'), findsOneWidget);

    final approveMaterials = find.byKey(
      const ValueKey('subscription-open-audit-approve-materials'),
    );
    await tester.ensureVisible(approveMaterials);
    await tester.pumpAndSettle();
    await tester.tap(approveMaterials);
    await tester.pumpAndSettle();
    expect(find.text('业务准入确认'), findsOneWidget);
    expect(find.text('通过准入审核'), findsOneWidget);

    final approveAdmission = find.byKey(
      const ValueKey('subscription-open-audit-approve-admission'),
    );
    await tester.ensureVisible(approveAdmission);
    await tester.pumpAndSettle();
    await tester.tap(approveAdmission);
    await tester.pumpAndSettle();

    expect(find.text('TosWMS 订阅申请已通过审核'), findsOneWidget);
    expect(find.text('订阅审核列表'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(
          const ValueKey('subscription-open-audit-row-APP-2026-0002'),
        ),
        matching: find.text('审核通过'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('审核人员可要求补充材料并校验原因必填', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(
        initialLocation: '/platform/tenant/qualification-review',
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('qualification-review-row-Q-2026-0004')),
    );
    await tester.pumpAndSettle();
    final supplementButton = find.byKey(
      const ValueKey('qualification-request-supplement'),
    );
    await tester.ensureVisible(supplementButton);
    await tester.pumpAndSettle();
    await tester.tap(supplementButton);
    await tester.pumpAndSettle();

    expect(find.text('要求补充资质材料'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '发送补充要求'));
    await tester.pumpAndSettle();
    expect(find.text('请填写补充要求'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('review-reason-field')),
      '请补充最新服务能力说明',
    );
    await tester.tap(find.widgetWithText(FilledButton, '发送补充要求'));
    await tester.pumpAndSettle();
    expect(find.text('已通知申请方补充资质材料'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('业务侧新提交的资质即时进入平台审核并回写共享状态', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final qualificationStore = QualificationStore();
    final reviewStore = PlatformReviewStore(
      qualificationStore: qualificationStore,
    );
    addTearDown(() {
      reviewStore.dispose();
      qualificationStore.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: QualificationReviewPage(store: reviewStore)),
      ),
    );
    await tester.pumpAndSettle();

    final submitted = qualificationStore.submit(
      companyName: 'Kumasi Digital Ltd.',
      registrationNumber: 'GH-KUM-2026-120',
      legalRepresentative: 'Kojo Mensah',
      documentType: 'Ghana Card',
      documentNumber: 'GHA-12009088',
      validity: '2025-01-01 至 2035-01-01',
      customerName: '星云科技有限公司',
    );
    await tester.pumpAndSettle();

    final row = find.byKey(
      ValueKey('qualification-review-row-${submitted.id}'),
    );
    expect(find.text('Kumasi Digital Ltd.'), findsOneWidget);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(
      find.text('企业资质审核 · ${submitted.id} · GH-KUM-2026-120'),
      findsOneWidget,
    );

    final approveButton = find.byKey(const ValueKey('qualification-approve'));
    await tester.ensureVisible(approveButton);
    await tester.pumpAndSettle();
    await tester.tap(approveButton);
    await tester.pumpAndSettle();

    expect(qualificationStore.qualificationById(submitted.id)?.status, '审核通过');
    expect(find.text('已通过 Kumasi Digital Ltd. 的资质审核'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
