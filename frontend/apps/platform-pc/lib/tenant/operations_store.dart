import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import 'operations_rules.dart';

/// 平台侧商业运营的内存业务状态，负责管理全部租户。
///
/// 当前端内仍以原型数据为主，集中维护数据后，各菜单页面之间的
/// 搜索、审核、启停、设置等操作可以保持一致并可跨页生效。
/// 与业务端租户控制台的状态边界见 `tenantConsoleLinkages`。
class OperationsStore extends ChangeNotifier {
  OperationsStore({
    AccessCredentialStore? credentialStore,
    QualificationStore? qualificationStore,
    ConsoleActivityStore? activityStore,
    BillingInvoiceStore? billingStore,
    CardWalletStore? cardWalletStore,
  }) : credentialStore = credentialStore ?? AccessCredentialStore.shared,
       qualificationStore = qualificationStore ?? QualificationStore.shared,
       activityStore = activityStore ?? ConsoleActivityStore.shared,
       billingStore = billingStore ?? BillingInvoiceStore.shared,
       cardWalletStore = cardWalletStore ?? CardWalletStore.shared,
       customers = List.of(_initialCustomers),
       members = List.of(_initialMembers),
       onboardings = List.of(_initialOnboardings),
       subscriptions = List.of(_initialSubscriptions),
       billingRecords = List.of(_initialBillingRecords),
       changeRequests = List.of(_initialChangeRequests),
       cancelRequests = List.of(_initialCancelRequests),
       teams = List.of(_initialTeams),
       apps = List.of(_initialApps) {
    this.credentialStore.addListener(_credentialsChanged);
    this.qualificationStore.addListener(_qualificationsChanged);
  }

  final AccessCredentialStore credentialStore;
  final QualificationStore qualificationStore;
  final ConsoleActivityStore activityStore;
  final BillingInvoiceStore billingStore;
  final CardWalletStore cardWalletStore;
  final List<OperationsCustomer> customers;
  final List<OperationsMember> members;
  final List<OperationsOnboarding> onboardings;
  final List<OperationsSubscription> subscriptions;
  final List<OperationsBillingRecord> billingRecords;
  final List<OperationsChangeRequest> changeRequests;
  final List<OperationsCancelRequest> cancelRequests;
  final List<OperationsTeam> teams;
  final List<OperationsApp> apps;
  List<AccessCredential> get apiTokens => credentialStore.credentials;
  CustomerRuleConfig customerRules = const CustomerRuleConfig();
  TeamRuleConfig teamRules = const TeamRuleConfig();
  ApplicationRuleConfig applicationRules = const ApplicationRuleConfig();
  QualificationRuleConfig qualificationRules = const QualificationRuleConfig();
  SubscriptionRuleConfig subscriptionRules = const SubscriptionRuleConfig();

  int _memberSequence = 100;
  int _appSequence = 100;

  void _credentialsChanged() => notifyListeners();
  void _qualificationsChanged() => notifyListeners();

  @override
  void dispose() {
    credentialStore.removeListener(_credentialsChanged);
    qualificationStore.removeListener(_qualificationsChanged);
    super.dispose();
  }

  CustomerQualification? qualificationForApp(String appId) {
    return qualificationStore.qualificationForApplication(appId);
  }

  CustomerQualification? qualificationForCustomer(String customerName) {
    return qualificationStore.qualificationForCustomer(customerName);
  }

  void updateCustomer(
    String id, {
    String? name,
    String? description,
    String? domain,
    String? timezone,
  }) {
    final customer = customers.firstWhere((item) => item.id == id);
    final previousName = customer.name;
    if (name != null && name.trim().isNotEmpty) {
      customer.name = name.trim();
    }
    if (customer.name != previousName) {
      qualificationStore.renameCustomer(previousName, customer.name);
    }
    if (description != null) customer.description = description.trim();
    if (domain != null) customer.domain = domain.trim();
    if (timezone != null) customer.timezone = timezone;
    notifyListeners();
  }

  void toggleCustomerStatus(String id) {
    final customer = customers.firstWhere((item) => item.id == id);
    customer.status = customer.status == '活跃' ? '已锁定' : '活跃';
    notifyListeners();
  }

  void inviteMember({
    required String name,
    required String email,
    required String role,
    required String customerName,
    required String teamName,
  }) {
    _memberSequence++;
    members.insert(
      0,
      OperationsMember(
        id: 'MEM-${_memberSequence.toString().padLeft(4, '0')}',
        name: name.trim(),
        email: email.trim(),
        role: role,
        status: '待接受',
        customerName: customerName,
        teamName: teamName,
        lastActive: '尚未登录',
      ),
    );
    activityStore.record(
      icon: Icons.person_add_alt_outlined,
      title: '邀请客户成员「${name.trim()}」',
      description: '$customerName · $role',
      tenantName: customerName,
    );
    notifyListeners();
  }

  void updateMemberRole(String id, String role) {
    members.firstWhere((item) => item.id == id).role = role;
    notifyListeners();
  }

  void toggleMemberStatus(String id) {
    final member = members.firstWhere((item) => item.id == id);
    member.status = member.status == '已停用' ? '活跃' : '已停用';
    notifyListeners();
  }

  void removeMember(String id) {
    members.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void resolveOnboarding(String id, String status, {String? note}) {
    final record = onboardings.firstWhere((item) => item.id == id);
    record.status = status;
    record.reviewNote = note?.trim().isNotEmpty == true ? note!.trim() : null;
    activityStore.record(
      icon: Icons.fact_check_outlined,
      title: '开户审核状态更新',
      description: '${record.companyName} · $status',
      tenantName: record.companyName,
    );
    notifyListeners();
  }

  void toggleAutoRenew(String id) {
    final item = subscriptions.firstWhere((record) => record.id == id);
    item.autoRenew = !item.autoRenew;
    activityStore.record(
      icon: Icons.autorenew_rounded,
      title: item.autoRenew ? '开启订阅自动续费' : '关闭订阅自动续费',
      description: '${item.customerName} · ${item.appName}',
      tenantName: item.customerName,
    );
    notifyListeners();
  }

  void changeSubscriptionPlan(String id, String plan, int monthlyPrice) {
    final subscription = subscriptions.firstWhere((item) => item.id == id);
    subscription.plan = plan;
    subscription.monthlyPrice = monthlyPrice;
    subscription.status = '变更生效';
    billingRecords.insert(
      0,
      OperationsBillingRecord(
        id: 'BILL-${billingRecords.length + 1}',
        date: '刚刚',
        customerName: subscription.customerName,
        appName: subscription.appName,
        plan: plan,
        amount: monthlyPrice,
        status: '待支付',
        method: '变更补差',
      ),
    );
    activityStore.record(
      icon: Icons.swap_horiz_rounded,
      title: '调整订阅套餐',
      description:
          '${subscription.customerName} · ${subscription.appName} → $plan',
      tenantName: subscription.customerName,
    );
    notifyListeners();
  }

  void renewSubscription(String id) {
    final item = subscriptions.firstWhere((record) => record.id == id);
    item.status = '已续费';
    billingRecords.insert(
      0,
      OperationsBillingRecord(
        id: 'BILL-${billingRecords.length + 1}',
        date: '刚刚',
        customerName: item.customerName,
        appName: item.appName,
        plan: item.plan,
        amount: item.monthlyPrice,
        status: '已支付',
        method: '运营续费',
      ),
    );
    activityStore.record(
      icon: Icons.payments_outlined,
      title: '为客户完成订阅续费',
      description: '${item.customerName} · ${item.appName}',
      tenantName: item.customerName,
    );
    notifyListeners();
  }

  void resolveChangeRequest(String id, bool approved, {String? note}) {
    final record = changeRequests.firstWhere((item) => item.id == id);
    record.status = approved ? '审核通过' : '审核未通过';
    record.reviewNote = note?.trim();
    if (approved) {
      for (final subscription in subscriptions) {
        if (subscription.customerName == record.customerName &&
            subscription.appName == record.appName &&
            subscription.instanceName == record.instanceName) {
          subscription.plan = record.toPlan;
          subscription.monthlyPrice = _planPrice(record.toPlan);
          break;
        }
      }
    }
    activityStore.record(
      icon: approved
          ? Icons.check_circle_outline_rounded
          : Icons.block_outlined,
      title: '变更审核${approved ? '通过' : '未通过'}',
      description:
          '${record.customerName} · ${record.appName} · ${record.toPlan}',
      tenantName: record.customerName,
    );
    notifyListeners();
  }

  void resolveCancelRequest(String id, bool approved, {String? note}) {
    final record = cancelRequests.firstWhere((item) => item.id == id);
    record.status = approved ? '已同意退订' : '已驳回';
    record.reviewNote = note?.trim();
    if (approved) {
      for (final subscription in subscriptions) {
        if (subscription.customerName == record.customerName &&
            subscription.appName == record.appName) {
          subscription.status = '退订待生效';
          subscription.autoRenew = false;
          break;
        }
      }
    }
    activityStore.record(
      icon: approved ? Icons.unsubscribe_outlined : Icons.block_outlined,
      title: '退订审核${approved ? '通过' : '驳回'}',
      description: '${record.customerName} · ${record.appName}',
      tenantName: record.customerName,
    );
    notifyListeners();
  }

  void updateTeam(
    String id, {
    String? name,
    String? description,
    String? defaultRole,
    bool? requireAdminMfa,
    int? inviteExpiryDays,
    bool? allowJoinRequests,
  }) {
    final team = teams.firstWhere((item) => item.id == id);
    if (name != null && name.trim().isNotEmpty) team.name = name.trim();
    if (description != null) team.description = description.trim();
    if (defaultRole != null) team.defaultRole = defaultRole;
    if (requireAdminMfa != null) team.requireAdminMfa = requireAdminMfa;
    if (inviteExpiryDays != null) team.inviteExpiryDays = inviteExpiryDays;
    if (allowJoinRequests != null) team.allowJoinRequests = allowJoinRequests;
    notifyListeners();
  }

  OperationsApp createApp({
    required String name,
    required String key,
    required String customerName,
    required String description,
  }) {
    _appSequence++;
    final app = OperationsApp(
      id: 'APP-${_appSequence.toString().padLeft(4, '0')}',
      name: name.trim(),
      key: key.trim(),
      customerName: customerName,
      category: '自定义应用',
      status: '运行中',
      description: description.trim(),
      createdAt: '刚刚',
    );
    apps.insert(0, app);
    qualificationStore.linkApplication(
      appId: app.id,
      appName: app.name,
      customerName: customerName,
      qualificationId: qualificationStore
          .qualificationForCustomer(customerName)
          ?.id,
    );
    notifyListeners();
    return app;
  }

  void updateApp(String id, {String? name, String? description}) {
    final app = apps.firstWhere((item) => item.id == id);
    if (name != null && name.trim().isNotEmpty) app.name = name.trim();
    if (description != null) app.description = description.trim();
    qualificationStore.renameApplication(app.id, app.name);
    notifyListeners();
  }

  void updateAppPermissions(String id, Set<String> permissions) {
    final app = apps.firstWhere((item) => item.id == id);
    app.permissions
      ..clear()
      ..addAll(permissions);
    notifyListeners();
  }

  void toggleAppStatus(String id) {
    final app = apps.firstWhere((item) => item.id == id);
    app.status = app.status == '运行中' ? '已停用' : '运行中';
    qualificationStore.updateApplicationStatus(app.id, app.status);
    notifyListeners();
  }

  void deleteApp(String id) {
    apps.removeWhere((item) => item.id == id);
    qualificationStore.unlinkApplication(id);
    notifyListeners();
  }

  AccessCredential createApiToken({
    required String name,
    required String scope,
    AccessCredentialOwner owner = AccessCredentialOwner.platform,
    String ownerName = '平台商业运营',
    String appId = '',
    String appName = '',
    List<String> appIds = const [],
    List<String> appNames = const [],
    String? auditStatus,
    int? validityDays,
    bool permanent = false,
  }) {
    return credentialStore.create(
      name: name,
      localName: name,
      scope: scope,
      owner: owner,
      ownerName: ownerName,
      appId: appId,
      appName: appName,
      appIds: appIds,
      appNames: appNames,
      auditStatus: auditStatus,
      validityDays: validityDays,
      permanent: permanent,
    );
  }

  void toggleApiToken(String id) {
    credentialStore.toggle(id);
  }

  void deleteApiToken(String id) {
    credentialStore.revoke(id);
  }

  void approveApiToken(String id, {String? note}) {
    credentialStore.approve(id, note: note);
  }

  void rejectApiToken(String id, {String? note}) {
    credentialStore.reject(id, note: note);
  }

  void requestApiTokenSupplement(String id, {String? note}) {
    credentialStore.requestSupplement(id, note: note);
  }

  void updateApiTokenPolicy(AccessCredentialPolicy policy) {
    credentialStore.updatePolicy(policy);
  }

  void updateCustomerRules(CustomerRuleConfig next) {
    customerRules = next;
    _recordRuleUpdate('客户规则', next.applicationIds);
  }

  void updateTeamRules(TeamRuleConfig next) {
    teamRules = next;
    _recordRuleUpdate('团队规则', next.applicationIds);
  }

  void updateApplicationRules(ApplicationRuleConfig next) {
    applicationRules = next;
    _recordRuleUpdate('应用规则', next.applicationIds);
  }

  void updateQualificationRules(QualificationRuleConfig next) {
    qualificationRules = next;
    _recordRuleUpdate('资质规则', next.applicationIds);
  }

  void updateSubscriptionRules(SubscriptionRuleConfig next) {
    subscriptionRules = next;
    _recordRuleUpdate('订阅规则', next.applicationIds);
  }

  void _recordRuleUpdate(String name, Set<String> applicationIds) {
    activityStore.record(
      icon: Icons.rule_outlined,
      title: '更新$name',
      description: '适用 ${applicationIds.length} 个业务端应用',
    );
    notifyListeners();
  }
}

int _planPrice(String plan) {
  return switch (plan) {
    '基础版' => 499,
    '专业版' => 999,
    '旗舰版' => 1999,
    _ => 999,
  };
}

class OperationsCustomer {
  OperationsCustomer({
    required this.id,
    required this.name,
    required this.owner,
    required this.email,
    required this.plan,
    required this.status,
    required this.createdAt,
    required this.description,
    required this.domain,
    required this.timezone,
    required this.memberCount,
    required this.appCount,
  });

  final String id;
  String name;
  final String owner;
  final String email;
  final String plan;
  String status;
  final String createdAt;
  String description;
  String domain;
  String timezone;
  final int memberCount;
  final int appCount;
}

class OperationsMember {
  OperationsMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    required this.customerName,
    required this.teamName,
    required this.lastActive,
  });

  final String id;
  final String name;
  final String email;
  String role;
  String status;
  final String customerName;
  final String teamName;
  final String lastActive;
}

class OperationsOnboarding {
  OperationsOnboarding({
    required this.id,
    required this.companyName,
    required this.applicant,
    required this.email,
    required this.submittedAt,
    required this.status,
    required this.note,
  });

  final String id;
  final String companyName;
  final String applicant;
  final String email;
  final String submittedAt;
  String status;
  final String note;
  String? reviewNote;
}

class OperationsSubscription {
  OperationsSubscription({
    required this.id,
    required this.customerName,
    required this.appName,
    required this.instanceName,
    required this.plan,
    required this.monthlyPrice,
    required this.status,
    required this.renewDate,
    required this.autoRenew,
    required this.seats,
  });

  final String id;
  final String customerName;
  final String appName;
  final String instanceName;
  String plan;
  int monthlyPrice;
  String status;
  final String renewDate;
  bool autoRenew;
  final int seats;
}

class OperationsBillingRecord {
  const OperationsBillingRecord({
    required this.id,
    required this.date,
    required this.customerName,
    required this.appName,
    required this.plan,
    required this.amount,
    required this.status,
    required this.method,
  });

  final String id;
  final String date;
  final String customerName;
  final String appName;
  final String plan;
  final int amount;
  final String status;
  final String method;
}

class OperationsChangeRequest {
  OperationsChangeRequest({
    required this.id,
    required this.customerName,
    required this.appName,
    required this.instanceName,
    required this.fromPlan,
    required this.toPlan,
    required this.effectiveDate,
    required this.reason,
    required this.submittedAt,
    required this.status,
  });

  final String id;
  final String customerName;
  final String appName;
  final String instanceName;
  final String fromPlan;
  final String toPlan;
  final String effectiveDate;
  final String reason;
  final String submittedAt;
  String status;
  String? reviewNote;
}

class OperationsCancelRequest {
  OperationsCancelRequest({
    required this.id,
    required this.customerName,
    required this.appName,
    required this.instanceName,
    required this.plan,
    required this.renewDate,
    required this.reason,
    required this.submittedAt,
    required this.status,
  });

  final String id;
  final String customerName;
  final String appName;
  final String instanceName;
  final String plan;
  final String renewDate;
  final String reason;
  final String submittedAt;
  String status;
  String? reviewNote;
}

class OperationsTeam {
  OperationsTeam({
    required this.id,
    required this.customerName,
    required this.name,
    required this.description,
    required this.owner,
    required this.memberCount,
    required this.appCount,
    required this.projectCount,
    required this.status,
    this.defaultRole = '成员',
    this.requireAdminMfa = true,
    this.inviteExpiryDays = 7,
    this.allowJoinRequests = false,
  });

  final String id;
  final String customerName;
  String name;
  String description;
  final String owner;
  final int memberCount;
  final int appCount;
  final int projectCount;
  String status;
  String defaultRole;
  bool requireAdminMfa;
  int inviteExpiryDays;
  bool allowJoinRequests;
}

class OperationsApp {
  OperationsApp({
    required this.id,
    required this.name,
    required this.key,
    required this.customerName,
    required this.category,
    required this.status,
    required this.description,
    required this.createdAt,
    Set<String>? permissions,
  }) : permissions = Set<String>.of(
         permissions ?? const {'应用查看', '成员访问', '数据导出', '集成配置'},
       );

  final String id;
  String name;
  final String key;
  final String customerName;
  final String category;
  String status;
  String description;
  final String createdAt;
  final Set<String> permissions;
}

final _initialCustomers = <OperationsCustomer>[
  OperationsCustomer(
    id: 'CUS-0001',
    name: '星云科技有限公司',
    owner: '张伟',
    email: 'zhangwei@xingyun.example',
    plan: '专业版',
    status: '活跃',
    createdAt: '2024-05-12 09:30',
    description: '面向跨境零售场景的数字化运营主体',
    domain: 'xingyun.example.com',
    timezone: 'Asia/Shanghai',
    memberCount: 18,
    appCount: 4,
  ),
  OperationsCustomer(
    id: 'CUS-0002',
    name: '蓝海贸易有限公司',
    owner: '李娜',
    email: 'lina@lanhai.example',
    plan: '基础版',
    status: '活跃',
    createdAt: '2024-05-11 16:42',
    description: '多站点零售与仓储协同客户',
    domain: 'lanhai.example.com',
    timezone: 'Asia/Shanghai',
    memberCount: 9,
    appCount: 3,
  ),
  OperationsCustomer(
    id: 'CUS-0003',
    name: '云端网络工作室',
    owner: '王强',
    email: 'wangqiang@cloudstudio.example',
    plan: '基础版',
    status: '已锁定',
    createdAt: '2024-04-28 11:05',
    description: '内容工作室，当前账号已暂停登录',
    domain: 'cloudstudio.example.com',
    timezone: 'UTC',
    memberCount: 6,
    appCount: 2,
  ),
  OperationsCustomer(
    id: 'CUS-0004',
    name: '恒信金融服务有限公司',
    owner: '赵敏',
    email: 'zhaomin@hengxin.example',
    plan: '旗舰版',
    status: '活跃',
    createdAt: '2024-04-15 14:20',
    description: '企业级数据与风险分析服务客户',
    domain: 'hengxin.example.com',
    timezone: 'Asia/Shanghai',
    memberCount: 26,
    appCount: 6,
  ),
  OperationsCustomer(
    id: 'CUS-0005',
    name: '晨曦教育科技有限公司',
    owner: '陈晨',
    email: 'chenchen@morningedu.example',
    plan: '基础版',
    status: '已锁定',
    createdAt: '2024-03-30 10:18',
    description: '课程平台与海外学习服务客户',
    domain: 'morningedu.example.com',
    timezone: 'Europe/London',
    memberCount: 12,
    appCount: 3,
  ),
];

final _initialMembers = <OperationsMember>[
  OperationsMember(
    id: 'MEM-0001',
    name: '张伟',
    email: 'zhangwei@example.com',
    role: '管理员',
    status: '活跃',
    customerName: '星云科技有限公司',
    teamName: '星云研发团队',
    lastActive: '今天 09:42',
  ),
  OperationsMember(
    id: 'MEM-0002',
    name: '李娜',
    email: 'lina@example.com',
    role: '成员',
    status: '活跃',
    customerName: '蓝海贸易有限公司',
    teamName: '蓝海仓储团队',
    lastActive: '今天 08:17',
  ),
  OperationsMember(
    id: 'MEM-0003',
    name: '王强',
    email: 'wangqiang@example.com',
    role: '成员',
    status: '已停用',
    customerName: '云端网络工作室',
    teamName: '云端内容团队',
    lastActive: '2026-03-02',
  ),
  OperationsMember(
    id: 'MEM-0004',
    name: '赵敏',
    email: 'zhaomin@example.com',
    role: '成员',
    status: '活跃',
    customerName: '恒信金融服务有限公司',
    teamName: '恒信数据团队',
    lastActive: '昨天 18:20',
  ),
];

final _initialOnboardings = <OperationsOnboarding>[
  OperationsOnboarding(
    id: 'ONB-2026-0012',
    companyName: '启明信息技术有限公司',
    applicant: '陈晨',
    email: 'chenchen@qiming.example',
    submittedAt: '2026-03-18 10:24',
    status: '待审核',
    note: '申请开通专业版客户空间，已完成企业主体认证。',
  ),
  OperationsOnboarding(
    id: 'ONB-2026-0011',
    companyName: '宏图物流有限公司',
    applicant: '刘洋',
    email: 'liuyang@hongtu.example',
    submittedAt: '2026-03-17 15:40',
    status: '待补充',
    note: '申请 WMS 仓储空间，需补充服务能力说明。',
  ),
  OperationsOnboarding(
    id: 'ONB-2026-0010',
    companyName: '绿源环保科技有限公司',
    applicant: '孙悦',
    email: 'sunyue@greenfuture.example',
    submittedAt: '2026-03-16 09:12',
    status: '待审核',
    note: '申请基础版客户空间，企业注册信息清晰。',
  ),
];

final _initialSubscriptions = <OperationsSubscription>[
  OperationsSubscription(
    id: 'SUB-2026-0001',
    customerName: '星云科技有限公司',
    appName: '官网门户',
    instanceName: '官网主站',
    plan: '基础版',
    monthlyPrice: 499,
    status: '已开通',
    renewDate: '2026-04-12',
    autoRenew: true,
    seats: 20,
  ),
  OperationsSubscription(
    id: 'SUB-2026-0002',
    customerName: '蓝海贸易有限公司',
    appName: '商城小程序',
    instanceName: '蓝海精选商城',
    plan: '基础版',
    monthlyPrice: 499,
    status: '已开通',
    renewDate: '2026-04-15',
    autoRenew: true,
    seats: 10,
  ),
  OperationsSubscription(
    id: 'SUB-2026-0003',
    customerName: '恒信金融服务有限公司',
    appName: '数据分析平台',
    instanceName: '风控分析空间',
    plan: '旗舰版',
    monthlyPrice: 1999,
    status: '已开通',
    renewDate: '2026-04-02',
    autoRenew: false,
    seats: 50,
  ),
  OperationsSubscription(
    id: 'SUB-2026-0004',
    customerName: '星云科技有限公司',
    appName: '内部 OA 系统',
    instanceName: '星云协同办公',
    plan: '基础版',
    monthlyPrice: 499,
    status: '已停用',
    renewDate: '2026-03-31',
    autoRenew: false,
    seats: 18,
  ),
];

const _initialBillingRecords = <OperationsBillingRecord>[
  OperationsBillingRecord(
    id: 'BILL-0012',
    date: '2026-03-12',
    customerName: '星云科技有限公司',
    appName: '官网门户',
    plan: '基础版',
    amount: 499,
    status: '已支付',
    method: '自动续费',
  ),
  OperationsBillingRecord(
    id: 'BILL-0011',
    date: '2026-03-15',
    customerName: '蓝海贸易有限公司',
    appName: '商城小程序',
    plan: '基础版',
    amount: 499,
    status: '已支付',
    method: '自动续费',
  ),
  OperationsBillingRecord(
    id: 'BILL-0010',
    date: '2026-03-02',
    customerName: '恒信金融服务有限公司',
    appName: '数据分析平台',
    plan: '旗舰版',
    amount: 1999,
    status: '已支付',
    method: '人工续费',
  ),
];

final _initialChangeRequests = <OperationsChangeRequest>[
  OperationsChangeRequest(
    id: 'CHG-2026-0018',
    customerName: '星云科技有限公司',
    appName: '官网门户',
    instanceName: '官网主站',
    fromPlan: '基础版',
    toPlan: '专业版',
    effectiveDate: '2026-04-01',
    reason: '新增海外站点与多语言内容运营',
    submittedAt: '2026-03-18 14:05',
    status: '待审核',
  ),
  OperationsChangeRequest(
    id: 'CHG-2026-0017',
    customerName: '蓝海贸易有限公司',
    appName: '商城小程序',
    instanceName: '蓝海精选商城',
    fromPlan: '专业版',
    toPlan: '旗舰版',
    effectiveDate: '2026-03-25',
    reason: '大促期间需要更高并发和营销能力',
    submittedAt: '2026-03-17 11:30',
    status: '待审核',
  ),
  OperationsChangeRequest(
    id: 'CHG-2026-0016',
    customerName: '晨曦教育科技有限公司',
    appName: '官网门户',
    instanceName: '晨曦课程门户',
    fromPlan: '基础版',
    toPlan: '专业版',
    effectiveDate: '2026-03-20',
    reason: '需要开放更多成员席位',
    submittedAt: '2026-03-16 16:20',
    status: '待审核',
  ),
];

final _initialCancelRequests = <OperationsCancelRequest>[
  OperationsCancelRequest(
    id: 'CXL-2026-0008',
    customerName: '宏图物流有限公司',
    appName: 'TosWMS',
    instanceName: '华南中心仓',
    plan: '专业版',
    renewDate: '2026-04-12',
    reason: '仓储业务调整，不再续订当前实例',
    submittedAt: '2026-03-18 09:40',
    status: '待审核',
  ),
  OperationsCancelRequest(
    id: 'CXL-2026-0007',
    customerName: '云端网络工作室',
    appName: '商城小程序',
    instanceName: '云端内容商城',
    plan: '基础版',
    renewDate: '2026-03-30',
    reason: '客户空间已锁定，不再继续使用',
    submittedAt: '2026-03-17 17:25',
    status: '待审核',
  ),
];

final _initialTeams = <OperationsTeam>[
  OperationsTeam(
    id: 'TEAM-001',
    customerName: '星云科技有限公司',
    name: '星云研发团队',
    description: '负责官网、内部 OA 与数据分析平台研发运维',
    owner: '张伟',
    memberCount: 12,
    appCount: 4,
    projectCount: 8,
    status: '活跃',
  ),
  OperationsTeam(
    id: 'TEAM-002',
    customerName: '星云科技有限公司',
    name: '星云运营团队',
    description: '负责多站点商城运营与会员增长',
    owner: '张伟',
    memberCount: 6,
    appCount: 3,
    projectCount: 5,
    status: '活跃',
  ),
  OperationsTeam(
    id: 'TEAM-003',
    customerName: '蓝海贸易有限公司',
    name: '蓝海仓储团队',
    description: '管理跨境仓储、库存与履约流程',
    owner: '李娜',
    memberCount: 9,
    appCount: 3,
    projectCount: 4,
    status: '活跃',
  ),
  OperationsTeam(
    id: 'TEAM-004',
    customerName: '恒信金融服务有限公司',
    name: '恒信数据团队',
    description: '数据治理、风险分析与报表交付',
    owner: '赵敏',
    memberCount: 18,
    appCount: 6,
    projectCount: 12,
    status: '活跃',
  ),
];

final _initialApps = <OperationsApp>[
  OperationsApp(
    id: 'APP-0001',
    name: '官网门户',
    key: 'web-portal',
    customerName: '星云科技有限公司',
    category: '门户',
    status: '运行中',
    description: '对外展示的公司官网与内容门户',
    createdAt: '2024-06-01 10:00',
  ),
  OperationsApp(
    id: 'APP-0002',
    name: '商城小程序',
    key: 'mall-mini',
    customerName: '蓝海贸易有限公司',
    category: '零售',
    status: '运行中',
    description: '跨境零售商城与会员营销小程序',
    createdAt: '2024-06-15 14:30',
  ),
  OperationsApp(
    id: 'APP-0003',
    name: '内部 OA 系统',
    key: 'internal-oa',
    customerName: '星云科技有限公司',
    category: '内部办公',
    status: '已停用',
    description: '审批、协同与内部流程管理系统',
    createdAt: '2024-03-20 09:12',
  ),
  OperationsApp(
    id: 'APP-0004',
    name: '数据分析平台',
    key: 'data-insights',
    customerName: '恒信金融服务有限公司',
    category: '数据服务',
    status: '运行中',
    description: '指标分析、报表与风险洞察平台',
    createdAt: '2024-07-02 16:45',
  ),
];
