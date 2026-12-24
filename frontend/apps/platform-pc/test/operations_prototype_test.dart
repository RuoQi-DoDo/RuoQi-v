import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_platform_pc/console/review/review_store.dart';
import 'package:ruoqi_platform_pc/main.dart';
import 'package:ruoqi_platform_pc/tenant/api_auth_module/api_token_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/api_auth_module/token_audit_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/api_auth_module/token_rules_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/operations_store.dart';
import 'package:ruoqi_platform_pc/tenant/project_module/project_list_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/project_module/project_settings_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/project_module/subscription_change_audit_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/project_module/subscription_list_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/team_space_module/team_settings_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/tenant_module/member_manage_page/index.dart';
import 'package:ruoqi_platform_pc/tenant/tenant_module/tenant_list_page/index.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: ruoQiTheme(),
      home: Scaffold(body: child),
    );
  }

  testWidgets('客户空间支持搜索并解除客户锁定', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OperationsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(TenantListBody(store: store)));
    expect(find.text('星云科技有限公司'), findsOneWidget);
    expect(find.text('云端网络工作室'), findsOneWidget);

    final search = find.byKey(const ValueKey('customer-list-search'));
    await tester.enterText(
      find.descendant(of: search, matching: find.byType(TextField)),
      '云端',
    );
    await tester.pumpAndSettle();
    expect(find.text('云端网络工作室'), findsOneWidget);
    expect(find.text('星云科技有限公司'), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, '重置'));
    await tester.pumpAndSettle();
    final lockedRow = find.byKey(const ValueKey('customer-row-CUS-0003'));
    await tester.tap(
      find.descendant(of: lockedRow, matching: find.byIcon(Icons.more_horiz)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('解除锁定'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '解除锁定'));
    await tester.pumpAndSettle();

    expect(store.customers[2].status, '活跃');
    expect(
      find.descendant(of: lockedRow, matching: find.text('活跃')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('成员管理支持邀请成员并即时加入列表', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OperationsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(MemberManageBody(store: store)));
    await tester.tap(find.widgetWithText(FilledButton, '邀请成员'));
    await tester.pumpAndSettle();

    final nameField = find.byKey(const ValueKey('invite-member-name'));
    final emailField = find.byKey(const ValueKey('invite-member-email'));
    await tester.enterText(
      find.descendant(of: nameField, matching: find.byType(TextField)),
      '周宁',
    );
    await tester.enterText(
      find.descendant(of: emailField, matching: find.byType(TextField)),
      'zhouning@example.com',
    );
    await tester.tap(find.widgetWithText(FilledButton, '发送邀请'));
    await tester.pumpAndSettle();

    expect(store.members.first.name, '周宁');
    expect(find.text('zhouning@example.com'), findsOneWidget);
    expect(find.textContaining('邀请已发送至'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('变更审核确认后同步更新订阅变更状态', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OperationsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(SubscriptionChangeAuditBody(store: store)));
    await tester.tap(find.widgetWithText(FilledButton, '通过').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('audit-optional-confirm')));
    await tester.pumpAndSettle();

    expect(store.changeRequests.first.status, '审核通过');
    expect(store.subscriptions.first.plan, '专业版');
    expect(tester.takeException(), isNull);
  });

  testWidgets('应用规则按应用切换并维护访问权限', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OperationsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(ProjectSettingsBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('应用规则'), findsOneWidget);

    await tester.tap(find.text('商城小程序').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '访问权限'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('project-permission-集成配置')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '保存权限'));
    await tester.pumpAndSettle();
    expect(
      store.apps.firstWhere((item) => item.id == 'APP-0002').permissions,
      isNot(contains('集成配置')),
    );

    await tester.tap(find.widgetWithText(ChoiceChip, '基本信息'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('project-settings-name')),
      '蓝海商城',
    );
    await tester.ensureVisible(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(store.apps.firstWhere((item) => item.id == 'APP-0002').name, '蓝海商城');
    expect(tester.takeException(), isNull);
  });

  testWidgets('订阅列表支持状态筛选、搜索与续费', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OperationsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(SubscriptionListBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('星云科技有限公司 · 官网门户'), findsOneWidget);
    expect(find.textContaining('内部 OA 系统'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '已停用'));
    await tester.pumpAndSettle();
    expect(find.textContaining('内部 OA 系统'), findsOneWidget);
    expect(find.text('星云科技有限公司 · 官网门户'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, '全部'));
    await tester.pumpAndSettle();
    final search = find.byKey(const ValueKey('subscription-list-search'));
    await tester.enterText(
      find.descendant(of: search, matching: find.byType(TextField)),
      '恒信',
    );
    await tester.pumpAndSettle();
    expect(find.text('恒信金融服务有限公司 · 数据分析平台'), findsOneWidget);
    expect(find.text('星云科技有限公司 · 官网门户'), findsNothing);

    await tester.tap(find.widgetWithText(OutlinedButton, '重置'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '续费').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '确认续费'));
    await tester.pumpAndSettle();
    expect(store.subscriptions.first.status, '已续费');
    expect(tester.takeException(), isNull);
  });

  testWidgets('API 令牌与客户侧密钥共享同一套访问凭证', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final credentials = AccessCredentialStore(
      initial: initialAccessCredentials,
    );
    final store = OperationsStore(credentialStore: credentials);
    addTearDown(() {
      store.dispose();
      credentials.dispose();
    });

    await tester.pumpWidget(wrap(ApiTokenBody(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('令牌列表'), findsOneWidget);
    expect(find.text('生产环境'), findsOneWidget);
    expect(find.text('AmieMall'), findsWidgets);
    expect(find.text('WMS 货主端'), findsWidgets);
    expect(find.text('星云科技有限公司 · AmieMall'), findsOneWidget);
    expect(find.text('rkp_live_****3f2a'), findsOneWidget);
    expect(find.text('客户侧密钥'), findsOneWidget);
    expect(find.text('TosERP'), findsWidgets);

    store.toggleApiToken('cred_prod');
    await tester.pumpAndSettle();
    expect(
      credentials.credentials
          .firstWhere((item) => item.id == 'cred_prod')
          .status,
      '已禁用',
    );

    store.createApiToken(
      name: '客户门户',
      scope: '客户与订阅读写',
      owner: AccessCredentialOwner.customer,
      ownerName: '星云科技有限公司 · AmieMall',
    );
    await tester.pumpAndSettle();
    expect(find.text('客户门户'), findsOneWidget);
    expect(credentials.forOwner(AccessCredentialOwner.customer).length, 4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('令牌审核通过后同步凭证归属、应用和启用状态', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final credentials = AccessCredentialStore(
      initial: initialAccessCredentials,
    );
    final store = OperationsStore(credentialStore: credentials);
    addTearDown(() {
      store.dispose();
      credentials.dispose();
    });

    await tester.pumpWidget(wrap(TokenAuditBody(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('令牌审核'), findsOneWidget);
    expect(find.text('ERP 订单同步申请'), findsOneWidget);
    expect(find.text('TosERP'), findsOneWidget);

    final pendingRow = find.byKey(
      const ValueKey('token-audit-row-cred_erp_review'),
    );
    await tester.tap(
      find.descendant(of: pendingRow, matching: find.byIcon(Icons.more_horiz)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('通过'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '通过审核'));
    await tester.pumpAndSettle();

    final reviewed = credentials.credentials.firstWhere(
      (item) => item.id == 'cred_erp_review',
    );
    expect(reviewed.auditStatus, AccessCredentialAuditStatus.approved);
    expect(reviewed.status, '启用');
    expect(reviewed.enabled, isTrue);
    expect(find.text('令牌审核已通过并启用'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('令牌规则可统一配置审核、应用绑定与安全约束', (tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final credentials = AccessCredentialStore(
      initial: initialAccessCredentials,
    );
    final store = OperationsStore(credentialStore: credentials);
    addTearDown(() {
      store.dispose();
      credentials.dispose();
    });

    await tester.pumpWidget(wrap(TokenRulesBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('令牌规则'), findsOneWidget);
    expect(credentials.policy.requireApprovalForCustomer, isTrue);

    await tester.tap(find.byKey(const ValueKey('token-rule-require-review')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('token-rule-require-ip')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('token-rules-save')));
    await tester.tap(find.byKey(const ValueKey('token-rules-save')));
    await tester.pumpAndSettle();

    expect(credentials.policy.requireApprovalForCustomer, isFalse);
    expect(credentials.policy.requireIpWhitelist, isTrue);
    expect(find.text('令牌规则已保存'), findsOneWidget);

    final token = store.createApiToken(
      name: '应用直连',
      scope: '客户与订阅只读',
      owner: AccessCredentialOwner.customer,
      ownerName: '星云科技有限公司 · AmieMall',
      appId: 'amie-mall',
      appName: 'AmieMall',
    );
    expect(token.auditStatus, AccessCredentialAuditStatus.approved);
    expect(token.enabled, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('客户应用与企业资质状态联动并约束启用', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final qualifications = QualificationStore(
      initialQualifications: initialCustomerQualifications,
      initialLinks: initialQualificationApplicationLinks,
    );
    final reviewStore = PlatformReviewStore(qualificationStore: qualifications);
    final store = OperationsStore(qualificationStore: qualifications);
    addTearDown(() {
      store.dispose();
      reviewStore.dispose();
      qualifications.dispose();
    });

    await tester.pumpWidget(wrap(ProjectListBody(store: store)));
    await tester.pumpAndSettle();

    expect(find.text('Growth Partner Ltd. · 审核通过'), findsOneWidget);
    expect(find.text('Accra Growth Partner Ltd. · 审核中'), findsOneWidget);
    expect(find.text('Tema Partner Ltd. · 审核未通过'), findsOneWidget);

    reviewStore.approveQualification('Q-2026-0002');
    await tester.pumpAndSettle();
    expect(find.text('Accra Growth Partner Ltd. · 审核通过'), findsOneWidget);

    final disabledAppRow = find.byKey(
      const ValueKey('project-list-row-APP-0003'),
    );
    await tester.tap(
      find.descendant(
        of: disabledAppRow,
        matching: find.byIcon(Icons.more_horiz),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('启用'));
    await tester.pumpAndSettle();

    expect(
      store.apps.firstWhere((item) => item.id == 'APP-0003').status,
      '已停用',
    );
    expect(find.textContaining('暂不能启用应用'), findsOneWidget);

    final created = store.createApp(
      name: 'Accra 运营中心',
      key: 'accra-ops',
      customerName: '蓝海贸易有限公司',
      description: '资质通过后创建的客户应用',
    );
    await tester.pumpAndSettle();
    expect(
      qualifications.linkForApplication(created.id)?.qualificationId,
      'Q-2026-0002',
    );
    expect(
      find.descendant(
        of: find.byKey(ValueKey('project-list-row-${created.id}')),
        matching: find.text('Accra Growth Partner Ltd. · 审核通过'),
      ),
      findsOneWidget,
    );

    store.deleteApp(created.id);
    await tester.pumpAndSettle();
    expect(qualifications.linkForApplication(created.id), isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('团队规则按团队切换并可保存安全策略', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = OperationsStore();
    addTearDown(store.dispose);

    await tester.pumpWidget(wrap(TeamSettingsBody(store: store)));
    await tester.pumpAndSettle();
    expect(find.text('团队规则'), findsOneWidget);

    await tester.tap(find.text('蓝海仓储团队').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, '安全设置'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-settings-require-mfa')));
    await tester.tap(find.widgetWithText(ChoiceChip, '30 天'));
    await tester.tap(find.widgetWithText(FilledButton, '保存安全设置'));
    await tester.pumpAndSettle();

    final team = store.teams.firstWhere((item) => item.name == '蓝海仓储团队');
    expect(team.requireAdminMfa, isFalse);
    expect(team.inviteExpiryDays, 30);

    await tester.tap(find.widgetWithText(ChoiceChip, '基本信息'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byKey(const ValueKey('team-settings-name')),
        matching: find.byType(TextField),
      ),
      '蓝海履约团队',
    );
    await tester.tap(find.widgetWithText(FilledButton, '保存'));
    await tester.pumpAndSettle();
    expect(store.teams.firstWhere((item) => item.id == team.id).name, '蓝海履约团队');
    expect(tester.takeException(), isNull);
  });

  testWidgets('商业运营全部菜单页面可打开且无布局异常', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final id in const [
      'tenant-list',
      'members',
      'onboarding-audit',
      'tenant-settings',
      'subscription-list',
      'billing',
      'subscription-open-audit',
      'subscription-change-audit',
      'subscription-cancel-audit',
      'team-space',
      'role-permissions',
      'team-settings',
      'tasks',
      'activity',
      'project-list',
      'project-settings',
      'qualification-list',
      'qualification-review',
      'api-tokens',
      'token-audit',
      'token-rules',
    ]) {
      await tester.pumpWidget(
        PlatformApp(key: ValueKey(id), initialLocation: '/platform/tenant/$id'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$id 页面不应出现布局异常');
    }
  });

  testWidgets('规则与令牌页面在窄屏控制台保持可操作布局', (tester) async {
    tester.view.physicalSize = const Size(1152, 903);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final id in const [
      'project-settings',
      'team-settings',
      'token-audit',
      'token-rules',
    ]) {
      await tester.pumpWidget(
        PlatformApp(key: ValueKey(id), initialLocation: '/platform/tenant/$id'),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$id 页面不应出现布局溢出');
    }
  });
}
