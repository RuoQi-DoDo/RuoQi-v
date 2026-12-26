import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import 'finance/card_wallet_store.dart';
import 'team/data/team_fixtures.dart';
import 'team/models/team_models.dart';

typedef BusinessQualificationRecord = CustomerQualification;

class BusinessQualificationDraft {
  const BusinessQualificationDraft({
    required this.companyName,
    required this.registrationNumber,
    required this.legalRepresentative,
    required this.documentType,
    required this.documentNumber,
    required this.validity,
  });

  final String companyName;
  final String registrationNumber;
  final String legalRepresentative;
  final String documentType;
  final String documentNumber;
  final String validity;
}

class BusinessApplicationRecord {
  const BusinessApplicationRecord({
    required this.id,
    required this.appId,
    required this.appName,
    required this.entryName,
    required this.cooperationIdentity,
    required this.qualificationId,
    required this.companyName,
    required this.registrationNumber,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.appFields,
    required this.status,
    required this.note,
    required this.submittedAt,
  });

  final String id;
  final String appId;
  final String appName;
  final String entryName;
  final String cooperationIdentity;
  final String qualificationId;
  final String companyName;
  final String registrationNumber;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final Map<String, String> appFields;
  final String status;
  final String note;
  final String submittedAt;
}

class BusinessApplicationDraft {
  const BusinessApplicationDraft({
    required this.appId,
    required this.appName,
    required this.entryName,
    required this.cooperationIdentity,
    required this.qualificationId,
    required this.companyName,
    required this.registrationNumber,
    required this.contactName,
    required this.contactEmail,
    required this.contactPhone,
    required this.appFields,
  });

  final String appId;
  final String appName;
  final String entryName;
  final String cooperationIdentity;
  final String qualificationId;
  final String companyName;
  final String registrationNumber;
  final String contactName;
  final String contactEmail;
  final String contactPhone;
  final Map<String, String> appFields;
}

class BusinessAuthorizationDraft {
  const BusinessAuthorizationDraft({
    required this.appId,
    required this.appName,
    required this.scopes,
  });

  final String appId;
  final String appName;
  final List<String> scopes;
}

class BusinessSubscriptionRecord {
  BusinessSubscriptionRecord({
    required this.id,
    required this.appId,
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
  final String appId;
  final String appName;
  final String instanceName;
  String plan;
  int monthlyPrice;
  String status;
  final String renewDate;
  bool autoRenew;
  final int seats;
}

class BusinessInvoiceRecord {
  const BusinessInvoiceRecord({
    required this.id,
    required this.date,
    required this.appName,
    required this.plan,
    required this.amount,
    required this.status,
    required this.method,
  });

  final String id;
  final String date;
  final String appName;
  final String plan;
  final int amount;
  final String status;
  final String method;
}

class BusinessTeamProjectRecord {
  BusinessTeamProjectRecord({
    required this.id,
    required this.name,
    required this.owner,
    required this.merchant,
    required this.platform,
    required this.region,
    required this.members,
    required this.status,
  });

  final String id;
  String name;
  final String owner;
  final String merchant;
  final String platform;
  final String region;
  String members;
  String status;
}

class BusinessTeamApplicationRecord {
  BusinessTeamApplicationRecord({
    required this.id,
    required this.applicant,
    required this.type,
    required this.note,
    required this.submittedAt,
    required this.status,
  });

  final String id;
  final String applicant;
  final String type;
  final String note;
  final String submittedAt;
  String status;
}

class BusinessTeamApprovalRecord {
  BusinessTeamApprovalRecord({
    required this.id,
    required this.applicant,
    required this.email,
    required this.teamName,
    required this.description,
    required this.submittedAt,
    required this.status,
  });

  final String id;
  final String applicant;
  final String email;
  final String teamName;
  final String description;
  final String submittedAt;
  String status;
}

/// 业务端租户控制台的轻量内存状态，供资质管理、应用市场和订阅管理共享。
///
/// 该 Store 始终代表当前租户视角；对应平台侧管理入口与共享状态边界
/// 以 `tenantConsoleLinkages` 为准。
class BusinessConsoleStore extends ChangeNotifier {
  BusinessConsoleStore({
    AccessCredentialStore? credentialStore,
    QualificationStore? qualificationStore,
    ConsoleActivityStore? activityStore,
    BillingInvoiceStore? billingStore,
    CardWalletStore? cardWalletStore,
  }) : credentialStore = credentialStore ?? AccessCredentialStore.shared,
       qualificationStore = qualificationStore ?? QualificationStore.shared,
       activityStore = activityStore ?? ConsoleActivityStore.shared,
       billingStore = billingStore ?? BillingInvoiceStore.shared,
       cardWalletStore = cardWalletStore ?? CardWalletStore(),
       applications = List.of(_initialApplications),
       subscriptions = List.of(_initialSubscriptions),
       invoices = List.of(_initialInvoices),
       teams = List.of(initialTeams) {
    this.credentialStore.addListener(_credentialsChanged);
    this.qualificationStore.addListener(_qualificationsChanged);
  }

  final AccessCredentialStore credentialStore;
  final QualificationStore qualificationStore;
  final ConsoleActivityStore activityStore;
  final BillingInvoiceStore billingStore;
  final CardWalletStore cardWalletStore;
  final List<BusinessApplicationRecord> applications;
  final List<BusinessSubscriptionRecord> subscriptions;
  final List<BusinessInvoiceRecord> invoices;
  final List<TeamItem> teams;

  /// 工作台项目与应用的原型配置，按实体 ID 保存。
  final Map<String, String> projectNames = {};
  final Map<String, String> projectDescriptions = {};
  final Map<String, Set<String>> projectMembers = {};
  final Map<String, String> appNames = {};
  final Map<String, String> appDescriptions = {};
  final Map<String, Set<String>> appPermissions = {};
  final Map<String, String> teamDescriptions = {};

  final Map<String, List<TeamMember>> _teamMembers = {};
  final Map<String, List<TeamRole>> _teamRoles = {};
  final Map<String, List<BusinessTeamProjectRecord>> _teamProjects = {};
  final Map<String, List<BusinessTeamApplicationRecord>> _teamApplications = {};
  final Map<String, List<BusinessTeamApprovalRecord>> _teamApprovals = {};

  int _applicationSequence = 4;
  int _teamSequence = 6;
  int _teamProjectSequence = 20;

  void _credentialsChanged() => notifyListeners();

  void _qualificationsChanged() => notifyListeners();

  List<BusinessQualificationRecord> get qualifications {
    return qualificationStore.qualifications;
  }

  List<AccessCredential> get customerCredentials {
    return credentialStore.forOwner(AccessCredentialOwner.customer);
  }

  @override
  void dispose() {
    credentialStore.removeListener(_credentialsChanged);
    qualificationStore.removeListener(_qualificationsChanged);
    super.dispose();
  }

  List<BusinessQualificationRecord> get approvedQualifications {
    return qualifications
        .where((record) => record.status == '审核通过')
        .toList(growable: false);
  }

  BusinessQualificationRecord submitQualification(
    BusinessQualificationDraft draft,
  ) {
    return qualificationStore.submit(
      companyName: draft.companyName,
      registrationNumber: draft.registrationNumber,
      legalRepresentative: draft.legalRepresentative,
      documentType: draft.documentType,
      documentNumber: draft.documentNumber,
      validity: draft.validity,
      customerName: '星云科技有限公司',
    );
  }

  BusinessApplicationRecord submitApplication(BusinessApplicationDraft draft) {
    _applicationSequence++;
    final record = BusinessApplicationRecord(
      id:
          'APP-${DateTime.now().year}-'
          '${_applicationSequence.toString().padLeft(4, '0')}',
      appId: draft.appId,
      appName: draft.appName,
      entryName: draft.entryName,
      cooperationIdentity: draft.cooperationIdentity,
      qualificationId: draft.qualificationId,
      companyName: draft.companyName,
      registrationNumber: draft.registrationNumber,
      contactName: draft.contactName,
      contactEmail: draft.contactEmail,
      contactPhone: draft.contactPhone,
      appFields: Map.unmodifiable(draft.appFields),
      status: '待审核',
      note: '企业资料、业务联系人与应用申请信息已提交',
      submittedAt: '刚刚',
    );
    applications.insert(0, record);
    final monthlyPrice = switch (draft.appId) {
      'tospinomall' => 999,
      'toserp' => 1999,
      _ => 499,
    };
    final plan = switch (draft.appId) {
      'tospinomall' => '专业版',
      'toserp' => '旗舰版',
      _ => '基础版',
    };
    subscriptions.insert(
      0,
      BusinessSubscriptionRecord(
        id: 'SUB-APP-${_applicationSequence.toString().padLeft(4, '0')}',
        appId: draft.appId,
        appName: draft.appName,
        instanceName: draft.entryName,
        plan: plan,
        monthlyPrice: monthlyPrice,
        status: '订阅审核中',
        renewDate: '待开通',
        autoRenew: false,
        seats: 10,
      ),
    );
    activityStore.record(
      icon: Icons.assignment_outlined,
      title: '提交 ${draft.appName} 订阅申请',
      description: '${draft.entryName} · ${draft.companyName}',
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
    return record;
  }

  BusinessApplicationRecord authorizeApplication(
    BusinessAuthorizationDraft draft,
  ) {
    _applicationSequence++;
    final record = BusinessApplicationRecord(
      id:
          'APP-${DateTime.now().year}-'
          '${_applicationSequence.toString().padLeft(4, '0')}',
      appId: draft.appId,
      appName: draft.appName,
      entryName: '${draft.appName} 用户授权',
      cooperationIdentity: '用户授权',
      qualificationId: '',
      companyName: defaultBusinessTenantName,
      registrationNumber: '用户自助授权',
      contactName: '当前租户管理员',
      contactEmail: 'admin@xingyun.example',
      contactPhone: '--',
      appFields: {'授权方式': '用户授权', '授权范围': draft.scopes.join('、')},
      status: '已授权',
      note: '用户确认授权范围后立即生效，无需平台准入审核',
      submittedAt: '刚刚',
    );
    applications.insert(0, record);

    final existing = subscriptions
        .where((item) => item.appId == draft.appId)
        .firstOrNull;
    if (existing != null) {
      existing.status = '已开通';
    } else {
      subscriptions.insert(
        0,
        BusinessSubscriptionRecord(
          id: 'SUB-AUTH-${_applicationSequence.toString().padLeft(4, '0')}',
          appId: draft.appId,
          appName: draft.appName,
          instanceName: '${draft.appName} 用户授权实例',
          plan: '用户授权',
          monthlyPrice: 0,
          status: '已开通',
          renewDate: '授权有效期内',
          autoRenew: false,
          seats: 10,
        ),
      );
    }
    activityStore.record(
      icon: Icons.verified_user_outlined,
      title: '完成 ${draft.appName} 应用授权',
      description: draft.scopes.join('、'),
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
    return record;
  }

  List<BusinessApplicationRecord> applicationsForQualification(
    String qualificationId,
  ) {
    return applications
        .where((record) => record.qualificationId == qualificationId)
        .toList(growable: false);
  }

  void toggleSubscriptionAutoRenew(String id) {
    final item = subscriptions.firstWhere((record) => record.id == id);
    item.autoRenew = !item.autoRenew;
    activityStore.record(
      icon: Icons.autorenew_rounded,
      title: item.autoRenew ? '已开启订阅自动续费' : '已关闭订阅自动续费',
      description: '${item.appName} · ${item.instanceName}',
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
  }

  void changeSubscriptionPlan(String id, String plan, int monthlyPrice) {
    final item = subscriptions.firstWhere((record) => record.id == id);
    item.plan = plan;
    item.monthlyPrice = monthlyPrice;
    item.status = '变更已提交';
    invoices.insert(
      0,
      BusinessInvoiceRecord(
        id: 'INV-${invoices.length + 1}',
        date: '刚刚',
        appName: item.appName,
        plan: plan,
        amount: monthlyPrice,
        status: '待确认',
        method: '套餐变更',
      ),
    );
    activityStore.record(
      icon: Icons.swap_horiz_rounded,
      title: '提交订阅套餐变更',
      description: '${item.appName} · $plan',
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
  }

  void renewSubscription(String id) {
    final item = subscriptions.firstWhere((record) => record.id == id);
    item.status = '已续费';
    invoices.insert(
      0,
      BusinessInvoiceRecord(
        id: 'INV-${invoices.length + 1}',
        date: '刚刚',
        appName: item.appName,
        plan: item.plan,
        amount: item.monthlyPrice,
        status: '已支付',
        method: '在线续费',
      ),
    );
    activityStore.record(
      icon: Icons.payments_outlined,
      title: '完成订阅续费',
      description: '${item.appName} · ${item.plan}',
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
  }

  void requestCancellation(String id) {
    final item = subscriptions.firstWhere((record) => record.id == id);
    item.status = '退订审核中';
    item.autoRenew = false;
    activityStore.record(
      icon: Icons.cancel_presentation_outlined,
      title: '提交订阅退订申请',
      description: '${item.appName} · ${item.instanceName}',
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
  }

  // ── 团队列表与团队空间 ───────────────────────────────────────────────

  TeamItem createTeam({
    required String name,
    required Color accent,
    String organization = '深圳XX有限责任公司',
  }) {
    _teamSequence++;
    final team = TeamItem(
      name: name.trim(),
      id: 'team_$_teamSequence',
      organization: organization,
      applications: 0,
      projects: 0,
      lastAccess: '刚刚',
      role: '所有者',
      accent: accent,
    );
    ensureTeamWorkspace(team.id);
    teams.insert(0, team);
    activityStore.record(
      icon: Icons.groups_outlined,
      title: '创建团队「${team.name}」',
      description: team.organization,
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
    return team;
  }

  void updateTeam(
    String id, {
    String? name,
    String? organization,
    String? description,
  }) {
    final index = teams.indexWhere((item) => item.id == id);
    if (index < 0) return;
    final current = teams[index];
    teams[index] = TeamItem(
      name: name?.trim().isNotEmpty == true ? name!.trim() : current.name,
      id: current.id,
      organization: organization?.trim().isNotEmpty == true
          ? organization!.trim()
          : current.organization,
      applications: current.applications,
      projects: current.projects,
      lastAccess: current.lastAccess,
      role: current.role,
      accent: current.accent,
    );
    if (description != null) {
      teamDescriptions[id] = description.trim();
    }
    notifyListeners();
  }

  String teamDescriptionFor(String id) {
    return teamDescriptions[id] ?? '负责跨境店铺、供应链与团队协作。';
  }

  void touchTeams(Set<String> ids) {
    for (final (index, team) in teams.indexed) {
      if (!ids.contains(team.id)) continue;
      teams[index] = TeamItem(
        name: team.name,
        id: team.id,
        organization: team.organization,
        applications: team.applications,
        projects: team.projects,
        lastAccess: '刚刚',
        role: team.role,
        accent: team.accent,
      );
    }
    notifyListeners();
  }

  void leaveTeam(String id) {
    final teamName =
        teams.where((team) => team.id == id).firstOrNull?.name ?? id;
    teams.removeWhere((team) => team.id == id);
    _teamMembers.remove(id);
    _teamRoles.remove(id);
    _teamProjects.remove(id);
    _teamApplications.remove(id);
    _teamApprovals.remove(id);
    activityStore.record(
      icon: Icons.group_remove_outlined,
      title: '退出团队',
      description: teamName,
      tenantName: defaultBusinessTenantName,
    );
    notifyListeners();
  }

  void ensureTeamWorkspace(String teamId) {
    final teamIndex = teams.indexWhere((team) => team.id == teamId);
    _teamMembers.putIfAbsent(
      teamId,
      () => switch (teamIndex) {
        0 => List.of(initialMembers),
        1 => [
          const TeamMember(
            name: '李明',
            email: 'liming@example.com',
            role: '所有者',
            status: '活跃',
            projectCount: 3,
          ),
          const TeamMember(
            name: '张颖',
            email: 'zhangying@example.com',
            role: '管理员',
            status: '活跃',
            projectCount: 2,
          ),
          const TeamMember(
            name: '刘洋',
            email: 'liuyang@example.com',
            role: '普通成员',
            status: '活跃',
            projectCount: 1,
          ),
        ],
        2 => [
          const TeamMember(
            name: '周宁',
            email: 'zhouning@example.com',
            role: '所有者',
            status: '活跃',
            projectCount: 2,
          ),
          const TeamMember(
            name: '李娜',
            email: 'lina@example.com',
            role: '管理员',
            status: '活跃',
            projectCount: 2,
          ),
        ],
        _ => [
          const TeamMember(
            name: '李明',
            email: 'liming@example.com',
            role: '所有者',
            status: '活跃',
            projectCount: 0,
          ),
        ],
      },
    );
    _teamRoles.putIfAbsent(teamId, () => List.of(initialRoles));
    _teamProjects.putIfAbsent(
      teamId,
      () => [
        for (final item in _initialTeamProjects)
          BusinessTeamProjectRecord(
            id: item.id,
            name: item.name,
            owner: item.owner,
            merchant: item.merchant,
            platform: item.platform,
            region: item.region,
            members: item.members,
            status: item.status,
          ),
      ],
    );
    _teamApplications.putIfAbsent(
      teamId,
      () => [
        for (final item in _initialTeamApplications)
          BusinessTeamApplicationRecord(
            id: item.id,
            applicant: item.applicant,
            type: item.type,
            note: item.note,
            submittedAt: item.submittedAt,
            status: item.status,
          ),
      ],
    );
    _teamApprovals.putIfAbsent(
      teamId,
      () => [
        for (final item in _initialTeamApprovals)
          BusinessTeamApprovalRecord(
            id: item.id,
            applicant: item.applicant,
            email: item.email,
            teamName: item.teamName,
            description: item.description,
            submittedAt: item.submittedAt,
            status: item.status,
          ),
      ],
    );
  }

  List<TeamMember> membersFor(String teamId) {
    ensureTeamWorkspace(teamId);
    return _teamMembers[teamId]!;
  }

  List<TeamRole> rolesFor(String teamId) {
    ensureTeamWorkspace(teamId);
    return _teamRoles[teamId]!;
  }

  List<BusinessTeamProjectRecord> projectsFor(String teamId) {
    ensureTeamWorkspace(teamId);
    return _teamProjects[teamId]!;
  }

  List<BusinessTeamApplicationRecord> applicationsFor(String teamId) {
    ensureTeamWorkspace(teamId);
    return _teamApplications[teamId]!;
  }

  List<BusinessTeamApprovalRecord> approvalsFor(String teamId) {
    ensureTeamWorkspace(teamId);
    return _teamApprovals[teamId]!;
  }

  void addTeamMember(String teamId, TeamMember member) {
    membersFor(teamId).insert(0, member);
    notifyListeners();
  }

  void updateTeamMember(
    String teamId,
    String email, {
    String? role,
    String? status,
    int? projectCount,
  }) {
    final members = membersFor(teamId);
    final index = members.indexWhere((item) => item.email == email);
    if (index < 0) return;
    final current = members[index];
    members[index] = TeamMember(
      name: current.name,
      email: current.email,
      role: role ?? current.role,
      status: status ?? current.status,
      projectCount: projectCount ?? current.projectCount,
    );
    notifyListeners();
  }

  void removeTeamMember(String teamId, String email) {
    membersFor(teamId).removeWhere((item) => item.email == email);
    notifyListeners();
  }

  TeamRole createTeamRole(
    String teamId, {
    required String name,
    String description = '自定义角色',
  }) {
    final role = TeamRole(name.trim(), 0, description);
    rolesFor(teamId).insert(0, role);
    notifyListeners();
    return role;
  }

  void updateTeamRole(
    String teamId,
    String currentName, {
    required String name,
    String? description,
  }) {
    final roles = rolesFor(teamId);
    final index = roles.indexWhere((role) => role.name == currentName);
    if (index < 0) return;
    final current = roles[index];
    roles[index] = TeamRole(
      name.trim().isEmpty ? current.name : name.trim(),
      current.members,
      description ?? current.description,
    );
    notifyListeners();
  }

  void deleteTeamRole(String teamId, String name) {
    rolesFor(teamId).removeWhere((role) => role.name == name);
    notifyListeners();
  }

  BusinessTeamProjectRecord createTeamProject(
    String teamId, {
    required String name,
    String platform = 'TospinoMall · 商城',
    String region = '加纳',
  }) {
    _teamProjectSequence++;
    final record = BusinessTeamProjectRecord(
      id: 'project_$_teamProjectSequence',
      name: name.trim(),
      owner: '所有者：AmieMall',
      merchant: '不适用',
      platform: platform,
      region: region,
      members: '1 成员',
      status: '待授权',
    );
    projectsFor(teamId).insert(0, record);
    notifyListeners();
    return record;
  }

  void resolveTeamApplication(
    String teamId,
    String id, {
    required bool approved,
  }) {
    final list = applicationsFor(teamId);
    final index = list.indexWhere((item) => item.id == id);
    if (index < 0) return;
    list[index].status = approved ? '已同意' : '已拒绝';
    notifyListeners();
  }

  void resolveTeamApproval(String teamId, String id, {required bool approved}) {
    final list = approvalsFor(teamId);
    final index = list.indexWhere((item) => item.id == id);
    if (index < 0) return;
    list[index].status = approved ? '已同意' : '已拒绝';
    notifyListeners();
  }

  // ── 工作台项目 / 应用配置 ──────────────────────────────────────────

  void updateProjectSettings(
    String id, {
    required String name,
    required String description,
  }) {
    projectNames[id] = name.trim();
    projectDescriptions[id] = description.trim();
    notifyListeners();
  }

  void updateProjectMembers(String id, Set<String> members) {
    projectMembers[id] = Set.unmodifiable(members);
    notifyListeners();
  }

  void updateAppSettings(
    String id, {
    required String name,
    required String description,
  }) {
    appNames[id] = name.trim();
    appDescriptions[id] = description.trim();
    notifyListeners();
  }

  void updateAppPermissions(String id, Set<String> permissions) {
    appPermissions[id] = Set.unmodifiable(permissions);
    notifyListeners();
  }
}

const _initialApplications = <BusinessApplicationRecord>[
  BusinessApplicationRecord(
    id: 'APP-2026-0001',
    appId: 'toserp',
    appName: 'TosERP',
    entryName: 'tos-erp-growth-partner',
    cooperationIdentity: '商家',
    qualificationId: 'Q-2026-0001',
    companyName: 'Growth Partner Ltd.',
    registrationNumber: 'GP-2026-0088',
    contactName: 'Alex Mensah',
    contactEmail: 'alex@partner.com',
    contactPhone: '+233 20 000 0000',
    appFields: {'日均订单': '800 单', '对接系统': 'TosERP'},
    status: '待审核',
    note: '企业资料、业务联系人与应用申请信息已提交',
    submittedAt: '2026-03-04 09:26',
  ),
  BusinessApplicationRecord(
    id: 'APP-2026-0002',
    appId: 'toswms',
    appName: 'TosWMS',
    entryName: 'accra-growth-wms',
    cooperationIdentity: '服务商',
    qualificationId: 'Q-2026-0002',
    companyName: 'Accra Growth Partner Ltd.',
    registrationNumber: 'GH-ACC-2026-019',
    contactName: 'Akosua Boateng',
    contactEmail: 'akosua@accragrowth.example',
    contactPhone: '+233 24 880 1200',
    appFields: {'仓储面积': '1,200㎡', '服务区域': 'Accra'},
    status: '材料待补充',
    note: '需补充仓储服务能力证明',
    submittedAt: '2026-03-03 16:18',
  ),
  BusinessApplicationRecord(
    id: 'APP-2026-0003',
    appId: 'tospinomall',
    appName: 'TospinoMall',
    entryName: 'growth-partner-mall',
    cooperationIdentity: '商家',
    qualificationId: 'Q-2026-0001',
    companyName: 'Growth Partner Ltd.',
    registrationNumber: 'GP-2026-0088',
    contactName: 'Alex Mensah',
    contactEmail: 'alex@partner.com',
    contactPhone: '+233 20 000 0000',
    appFields: {'合作站点': 'Ghana', '主营类目': '家居 / 日用百货'},
    status: '已授权',
    note: '用户确认商品、订单与店铺授权范围后立即生效',
    submittedAt: '2026-02-28 16:11',
  ),
  BusinessApplicationRecord(
    id: 'APP-2026-0004',
    appId: 'tos-express',
    appName: 'Tos 快递',
    entryName: 'tema-express',
    cooperationIdentity: '合作伙伴',
    qualificationId: 'Q-2026-0003',
    companyName: 'Tema Partner Ltd.',
    registrationNumber: 'GH-TEM-2026-012',
    contactName: 'Yaw Mensah',
    contactEmail: 'yaw@temapartner.example',
    contactPhone: '+233 24 355 1122',
    appFields: {'配送区域': 'Greater Accra', '日均单量': '300 单'},
    status: '审核未通过',
    note: '关联企业资质未通过，请先完善资质信息',
    submittedAt: '2026-02-26 14:05',
  ),
];

final _initialSubscriptions = <BusinessSubscriptionRecord>[
  BusinessSubscriptionRecord(
    id: 'SUB-2026-0101',
    appId: 'tospinomall',
    appName: 'TospinoMall',
    instanceName: 'AmieMall 主店铺',
    plan: '专业版',
    monthlyPrice: 999,
    status: '已开通',
    renewDate: '2026-04-18',
    autoRenew: true,
    seats: 20,
  ),
  BusinessSubscriptionRecord(
    id: 'SUB-2026-0102',
    appId: 'toswms',
    appName: 'TosWMS',
    instanceName: '华南中心仓',
    plan: '基础版',
    monthlyPrice: 499,
    status: '已开通',
    renewDate: '2026-04-06',
    autoRenew: true,
    seats: 10,
  ),
  BusinessSubscriptionRecord(
    id: 'SUB-2026-0103',
    appId: 'toserp',
    appName: 'TosERP',
    instanceName: '商家协同空间',
    plan: '旗舰版',
    monthlyPrice: 1999,
    status: '已开通',
    renewDate: '2026-03-28',
    autoRenew: false,
    seats: 50,
  ),
];

const _initialInvoices = <BusinessInvoiceRecord>[
  BusinessInvoiceRecord(
    id: 'INV-0042',
    date: '2026-03-18',
    appName: 'TospinoMall',
    plan: '专业版',
    amount: 999,
    status: '已支付',
    method: '自动续费',
  ),
  BusinessInvoiceRecord(
    id: 'INV-0041',
    date: '2026-03-06',
    appName: 'TosWMS',
    plan: '基础版',
    amount: 499,
    status: '已支付',
    method: '自动续费',
  ),
  BusinessInvoiceRecord(
    id: 'INV-0040',
    date: '2026-02-28',
    appName: 'TosERP',
    plan: '旗舰版',
    amount: 1999,
    status: '已支付',
    method: '在线支付',
  ),
  BusinessInvoiceRecord(
    id: 'INV-0039',
    date: '2026-02-18',
    appName: 'TospinoMall',
    plan: '专业版',
    amount: 999,
    status: '已支付',
    method: '自动续费',
  ),
];

final _initialTeamProjects = <BusinessTeamProjectRecord>[
  BusinessTeamProjectRecord(
    id: 'project_01',
    name: '我是店铺名称',
    owner: '所有者：AmieMall',
    merchant: '深圳市爱米茂科技有限责任公司',
    platform: 'TospinoMall · 网店',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_02',
    name: '我是店铺名称',
    owner: '所有者：AmieMall',
    merchant: '张*',
    platform: 'TospinoMall · 网店',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_03',
    name: 'TospinoMall · 商城',
    owner: '所有者：AmieMall',
    merchant: '不适用',
    platform: 'TospinoMall · 商城',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_04',
    name: 'TosinoMall · 运营',
    owner: '所有者：AmieMall',
    merchant: '不适用',
    platform: 'TospinoMall · 运营',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_05',
    name: 'T仓',
    owner: '所有者：AmieMall',
    merchant: '深圳市爱米茂科技有限责任公司',
    platform: 'T仓 · 货主',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_06',
    name: 'T仓',
    owner: '所有者：AmieMall',
    merchant: '不适用',
    platform: 'T仓 · 供应商',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_07',
    name: 'T仓',
    owner: '所有者：AmieMall',
    merchant: '不适用',
    platform: 'T仓 · 仓库',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_08',
    name: 'T仓',
    owner: '所有者：AmieMall',
    merchant: '不适用',
    platform: 'T仓 · 运营',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
  BusinessTeamProjectRecord(
    id: 'project_09',
    name: 'TosDeliver · 用户',
    owner: '所有者：AmieMall',
    merchant: '不适用',
    platform: 'TosDeliver · 用户',
    region: '加纳',
    members: '3 成员',
    status: '已绑定',
  ),
];

final _initialTeamApplications = <BusinessTeamApplicationRecord>[
  BusinessTeamApplicationRecord(
    id: 'team_app_01',
    applicant: '陈晓',
    type: '个人加入',
    note: '负责跨境店铺运营，申请加入项目协作。',
    submittedAt: '2025-03-04 09:26',
    status: '待审核',
  ),
  BusinessTeamApplicationRecord(
    id: 'team_app_02',
    applicant: '苏州星河贸易',
    type: '团队加入',
    note: '申请以供应商身份加入 TospinoMall。',
    submittedAt: '2025-03-03 16:18',
    status: '待审核',
  ),
];

final _initialTeamApprovals = <BusinessTeamApprovalRecord>[
  BusinessTeamApprovalRecord(
    id: 'approval_01',
    applicant: '陈晓',
    email: 'chenxiao@example.com',
    teamName: '苏州团队',
    description: '负责跨境店铺运营，申请加入项目协作。',
    submittedAt: '2025-03-04 09:26',
    status: '待审核',
  ),
];
