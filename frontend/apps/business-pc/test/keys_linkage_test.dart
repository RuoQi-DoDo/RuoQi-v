import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_business_pc/console/account/pages/keys_page.dart';
import 'package:ruoqi_business_pc/console/workspace_store.dart';

void main() {
  testWidgets('客户侧密钥展示并同步平台 API 令牌状态', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final credentials = AccessCredentialStore(
      initial: initialAccessCredentials,
    );
    final store = BusinessConsoleStore(credentialStore: credentials);
    addTearDown(() {
      store.dispose();
      credentials.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: ruoQiTheme(),
        home: Scaffold(body: KeysPage(credentialStore: credentials)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('团队服务端集成'), findsOneWidget);
    expect(find.text('key_7f31c2a8'), findsOneWidget);
    expect(find.text('客户与订阅只读'), findsOneWidget);
    expect(find.text('店铺数据同步'), findsOneWidget);
    expect(find.text('key_1d94b6fe'), findsOneWidget);
    expect(find.text('AmieMall'), findsOneWidget);
    expect(find.text('WMS 货主端'), findsOneWidget);
    expect(find.text('ERP 订单同步申请'), findsOneWidget);

    final productionRow = find.byKey(const ValueKey('customer-key-cred_prod'));
    credentials.toggle('cred_prod');
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: productionRow, matching: find.text('已禁用')),
      findsOneWidget,
    );

    credentials.create(
      name: '平台下发密钥',
      localName: '平台下发密钥',
      scope: '客户数据读取',
      owner: AccessCredentialOwner.customer,
      ownerName: '星云科技有限公司 · AmieMall',
    );
    await tester.pumpAndSettle();
    expect(find.text('平台下发密钥'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '创建密钥'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('account-api-key-name')),
      '生产同步',
    );
    await tester.enterText(
      find.byKey(const ValueKey('account-api-key-validity-days')),
      '180',
    );
    await tester.tap(
      find.byKey(const ValueKey('account-api-key-app-wms-owner')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '创建'));
    await tester.pumpAndSettle();
    expect(find.text('生产同步 创建成功'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '我已保存'));
    await tester.pumpAndSettle();

    expect(find.text('生产同步'), findsOneWidget);
    final created = credentials.credentials.firstWhere(
      (item) => item.localName == '生产同步',
    );
    expect(created.appIds, ['amie-mall', 'wms-owner']);
    expect(created.appName, 'AmieMall、WMS 货主端');
    expect(created.auditStatus, AccessCredentialAuditStatus.pending);
    expect(created.validityDays, 180);
    expect(created.permanent, isFalse);
    expect(created.validityLabel, '180 天');

    await tester.tap(find.widgetWithText(FilledButton, '创建密钥'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('account-api-key-name')),
      '长期同步',
    );
    await tester.tap(find.byKey(const ValueKey('account-api-key-permanent')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '创建'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '我已保存'));
    await tester.pumpAndSettle();

    final longTerm = credentials.credentials.firstWhere(
      (item) => item.localName == '长期同步',
    );
    expect(longTerm.permanent, isTrue);
    expect(longTerm.validityLabel, '长期有效');
    expect(credentials.forOwner(AccessCredentialOwner.customer).length, 6);
    expect(tester.takeException(), isNull);
  });
}
