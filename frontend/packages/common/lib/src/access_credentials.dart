import 'package:material_ui/material_ui.dart';

import 'activity_feed.dart';

/// 访问凭证归属域。
enum AccessCredentialOwner { platform, customer, team }

/// 令牌审核状态。
abstract final class AccessCredentialAuditStatus {
  static const pending = '待审核';
  static const supplement = '材料待补充';
  static const approved = '审核通过';
  static const rejected = '审核未通过';

  static const values = [pending, supplement, approved, rejected];
}

/// 业务端可绑定访问凭证的应用。
class ConsoleCredentialApplication {
  const ConsoleCredentialApplication({required this.id, required this.name});

  final String id;
  final String name;
}

const consoleCredentialApplications = <ConsoleCredentialApplication>[
  ConsoleCredentialApplication(id: 'amie-mall', name: 'AmieMall'),
  ConsoleCredentialApplication(id: 'wms-owner', name: 'WMS 货主端'),
  ConsoleCredentialApplication(id: 'tos-erp', name: 'TosERP'),
  ConsoleCredentialApplication(id: 'tos-advertiser', name: 'TOS广告主'),
  ConsoleCredentialApplication(id: 'tos-store', name: 'TOS店铺'),
];

const platformCredentialApplication = ConsoleCredentialApplication(
  id: 'platform-operations',
  name: '平台商业运营',
);

/// 商业运营统一维护的令牌规则。
class AccessCredentialPolicy {
  const AccessCredentialPolicy({
    this.requireApprovalForCustomer = true,
    this.requireApplicationBinding = true,
    this.requireIpWhitelist = false,
    this.restrictHighRiskScopes = true,
    this.maxActiveTokensPerApplication = 3,
    this.defaultValidityDays = 90,
  });

  final bool requireApprovalForCustomer;
  final bool requireApplicationBinding;
  final bool requireIpWhitelist;
  final bool restrictHighRiskScopes;
  final int maxActiveTokensPerApplication;
  final int defaultValidityDays;

  AccessCredentialPolicy copyWith({
    bool? requireApprovalForCustomer,
    bool? requireApplicationBinding,
    bool? requireIpWhitelist,
    bool? restrictHighRiskScopes,
    int? maxActiveTokensPerApplication,
    int? defaultValidityDays,
  }) {
    return AccessCredentialPolicy(
      requireApprovalForCustomer:
          requireApprovalForCustomer ?? this.requireApprovalForCustomer,
      requireApplicationBinding:
          requireApplicationBinding ?? this.requireApplicationBinding,
      requireIpWhitelist: requireIpWhitelist ?? this.requireIpWhitelist,
      restrictHighRiskScopes:
          restrictHighRiskScopes ?? this.restrictHighRiskScopes,
      maxActiveTokensPerApplication:
          maxActiveTokensPerApplication ?? this.maxActiveTokensPerApplication,
      defaultValidityDays: defaultValidityDays ?? this.defaultValidityDays,
    );
  }
}

const defaultAccessCredentialPolicy = AccessCredentialPolicy();

/// 平台 API Token 与客户侧密钥共用的访问凭证模型。
class AccessCredential {
  AccessCredential({
    required this.id,
    required this.name,
    required this.localName,
    required this.accessKeyId,
    required this.maskedToken,
    required this.scope,
    required this.owner,
    required this.ownerName,
    required this.status,
    required this.createdAt,
    required this.lastUsedAt,
    this.appId = '',
    this.appName = '',
    this.auditStatus = AccessCredentialAuditStatus.approved,
    this.reviewNote,
  });

  final String id;

  /// 平台运营视角名称。
  String name;

  /// 客户侧展示名称。
  String localName;

  final String accessKeyId;
  final String maskedToken;
  String scope;
  final AccessCredentialOwner owner;
  final String ownerName;
  String status;
  final String createdAt;
  String lastUsedAt;

  /// 绑定的业务端应用；平台运营令牌可为空或为平台运营。
  final String appId;
  final String appName;

  /// 是否允许使用；客户侧令牌创建后通常需要平台审核。
  String auditStatus;
  String? reviewNote;

  bool get enabled =>
      status == '启用' && auditStatus == AccessCredentialAuditStatus.approved;

  String get tenantName {
    if (owner == AccessCredentialOwner.platform) return '';
    return ownerName.split(' · ').first;
  }
}

/// 访问凭证共享状态。平台端与业务端使用同一套模型和操作语义。
///
/// 对应关系：业务端「密钥」↔ 商业运营「令牌列表 / 令牌审核 / 令牌规则」。
/// 租户令牌必须记录所属业务端应用，并按审核状态决定是否可启用。
class AccessCredentialStore extends ChangeNotifier {
  AccessCredentialStore({
    List<AccessCredential>? initial,
    ConsoleActivityStore? activityStore,
    AccessCredentialPolicy? policy,
  }) : credentials = List.of(initial ?? initialAccessCredentials),
       activityStore = activityStore ?? ConsoleActivityStore.shared,
       policy = policy ?? defaultAccessCredentialPolicy;

  static final AccessCredentialStore shared = AccessCredentialStore();

  final List<AccessCredential> credentials;
  final ConsoleActivityStore activityStore;
  AccessCredentialPolicy policy;
  int _sequence = 100;

  List<AccessCredential> forOwner(AccessCredentialOwner owner) {
    return credentials
        .where((credential) => credential.owner == owner)
        .toList(growable: false);
  }

  List<AccessCredential> forApplication(
    String appId, {
    AccessCredentialOwner? owner,
  }) {
    return credentials
        .where(
          (credential) =>
              credential.appId == appId &&
              (owner == null || credential.owner == owner),
        )
        .toList(growable: false);
  }

  List<AccessCredential> forTenant(
    String tenantName, {
    AccessCredentialOwner? owner,
  }) {
    return credentials
        .where(
          (credential) =>
              credential.tenantName == tenantName &&
              (owner == null || credential.owner == owner),
        )
        .toList(growable: false);
  }

  List<AccessCredential> get pendingReview {
    return credentials
        .where(
          (credential) =>
              credential.owner != AccessCredentialOwner.platform &&
              credential.auditStatus != AccessCredentialAuditStatus.approved,
        )
        .toList(growable: false);
  }

  void updatePolicy(AccessCredentialPolicy next) {
    policy = next;
    activityStore.record(
      icon: Icons.rule_outlined,
      title: '更新 API 令牌规则',
      description:
          '默认有效期 ${next.defaultValidityDays} 天 · '
          '每应用最多 ${next.maxActiveTokensPerApplication} 个有效令牌',
    );
    notifyListeners();
  }

  AccessCredential create({
    required String name,
    required String localName,
    required String scope,
    required AccessCredentialOwner owner,
    required String ownerName,
    String appId = '',
    String appName = '',
    String? auditStatus,
  }) {
    _sequence++;
    final suffix = (0x7000 + _sequence).toRadixString(16).padLeft(4, '0');
    final resolvedAppId = appId.trim();
    final resolvedAppName = appName.trim().isEmpty
        ? resolvedAppId.isEmpty
              ? '未关联应用'
              : resolvedAppId
        : appName.trim();
    final customerRequiresReview =
        owner == AccessCredentialOwner.customer &&
        policy.requireApprovalForCustomer;
    final resolvedAuditStatus =
        auditStatus ??
        (customerRequiresReview
            ? AccessCredentialAuditStatus.pending
            : AccessCredentialAuditStatus.approved);
    final initialStatus =
        resolvedAuditStatus == AccessCredentialAuditStatus.approved
        ? '启用'
        : '已禁用';
    final credential = AccessCredential(
      id: 'cred_$_sequence',
      name: name.trim(),
      localName: localName.trim().isEmpty ? name.trim() : localName.trim(),
      accessKeyId: 'key_${suffix}7f31',
      maskedToken: owner == AccessCredentialOwner.platform
          ? 'rkp_ops_****$suffix'
          : 'rkp_live_****$suffix',
      scope: scope,
      owner: owner,
      ownerName: ownerName,
      status: initialStatus,
      createdAt: '刚刚',
      lastUsedAt: '尚未使用',
      appId: resolvedAppId,
      appName: resolvedAppName,
      auditStatus: resolvedAuditStatus,
    );
    credentials.insert(0, credential);
    activityStore.record(
      icon: Icons.vpn_key_outlined,
      title: '创建访问凭证「${credential.localName}」',
      description: '${credential.ownerName} · ${credential.appName}',
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
    return credential;
  }

  void toggle(String id) {
    final credential = credentials.firstWhere((item) => item.id == id);
    if (credential.auditStatus != AccessCredentialAuditStatus.approved) return;
    credential.status = credential.status == '启用' ? '已禁用' : '启用';
    activityStore.record(
      icon: Icons.vpn_key_outlined,
      title: '访问凭证「${credential.localName}」${credential.status}',
      description: credential.ownerName,
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
  }

  void revoke(String id) {
    final credential = credentials.where((item) => item.id == id).firstOrNull;
    credentials.removeWhere((item) => item.id == id);
    if (credential != null) {
      activityStore.record(
        icon: Icons.key_off_outlined,
        title: '撤销访问凭证「${credential.localName}」',
        description: credential.ownerName,
        tenantName: _tenantFor(credential),
      );
    }
    notifyListeners();
  }

  void approve(String id, {String? note}) {
    final credential = credentials.firstWhere((item) => item.id == id);
    credential.auditStatus = AccessCredentialAuditStatus.approved;
    credential.status = '启用';
    credential.reviewNote = note?.trim().isEmpty == true ? null : note?.trim();
    activityStore.record(
      icon: Icons.verified_user_outlined,
      title: '令牌审核通过「${credential.localName}」',
      description: '${credential.appName} · ${credential.scope}',
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
  }

  void reject(String id, {String? note}) {
    final credential = credentials.firstWhere((item) => item.id == id);
    credential.auditStatus = AccessCredentialAuditStatus.rejected;
    credential.status = '已禁用';
    credential.reviewNote = note?.trim().isEmpty == true ? null : note?.trim();
    activityStore.record(
      icon: Icons.block_outlined,
      title: '令牌审核未通过「${credential.localName}」',
      description:
          '${credential.appName} · ${credential.reviewNote ?? '不符合规则'}',
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
  }

  void requestSupplement(String id, {String? note}) {
    final credential = credentials.firstWhere((item) => item.id == id);
    credential.auditStatus = AccessCredentialAuditStatus.supplement;
    credential.status = '已禁用';
    credential.reviewNote = note?.trim().isEmpty == true ? null : note?.trim();
    activityStore.record(
      icon: Icons.fact_check_outlined,
      title: '令牌材料待补充「${credential.localName}」',
      description:
          '${credential.appName} · ${credential.reviewNote ?? '请补充说明'}',
      tenantName: _tenantFor(credential),
    );
    notifyListeners();
  }

  String _tenantFor(AccessCredential credential) {
    return credential.tenantName;
  }
}

final initialAccessCredentials = <AccessCredential>[
  AccessCredential(
    id: 'cred_prod',
    name: '生产环境',
    localName: '团队服务端集成',
    accessKeyId: 'key_7f31c2a8',
    maskedToken: 'rkp_live_****3f2a',
    scope: '客户与订阅只读',
    owner: AccessCredentialOwner.customer,
    ownerName: '星云科技有限公司 · AmieMall',
    status: '启用',
    createdAt: '2024-06-01',
    lastUsedAt: '2026-03-18',
    appId: 'amie-mall',
    appName: 'AmieMall',
    auditStatus: AccessCredentialAuditStatus.approved,
  ),
  AccessCredential(
    id: 'cred_test',
    name: '测试环境',
    localName: '集成测试',
    accessKeyId: 'key_test_9b17f2a4',
    maskedToken: 'rkp_test_****9b17',
    scope: '全量测试',
    owner: AccessCredentialOwner.platform,
    ownerName: '平台商业运营',
    status: '启用',
    createdAt: '2024-06-15',
    lastUsedAt: '2026-03-10',
    appId: platformCredentialApplication.id,
    appName: platformCredentialApplication.name,
    auditStatus: AccessCredentialAuditStatus.approved,
  ),
  AccessCredential(
    id: 'cred_data_sync',
    name: '数据同步',
    localName: '店铺数据同步',
    accessKeyId: 'key_1d94b6fe',
    maskedToken: 'rkp_live_****c4e8',
    scope: '客户数据读取',
    owner: AccessCredentialOwner.customer,
    ownerName: '星云科技有限公司 · WMS 货主端',
    status: '已禁用',
    createdAt: '2024-04-02',
    lastUsedAt: '2026-03-01',
    appId: 'wms-owner',
    appName: 'WMS 货主端',
    auditStatus: AccessCredentialAuditStatus.approved,
  ),
  AccessCredential(
    id: 'cred_erp_review',
    name: 'ERP 订单同步',
    localName: 'ERP 订单同步申请',
    accessKeyId: 'key_erp_63d9f4b1',
    maskedToken: 'rkp_live_****63d9',
    scope: '客户与订阅读写',
    owner: AccessCredentialOwner.customer,
    ownerName: '星云科技有限公司 · TosERP',
    status: '已禁用',
    createdAt: '2026-03-12',
    lastUsedAt: '尚未使用',
    appId: 'tos-erp',
    appName: 'TosERP',
    auditStatus: AccessCredentialAuditStatus.pending,
  ),
];
