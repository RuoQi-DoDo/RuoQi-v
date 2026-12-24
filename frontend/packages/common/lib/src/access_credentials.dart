import 'package:material_ui/material_ui.dart';

import 'activity_feed.dart';
import 'theme/tokens.dart';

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

/// 业务端应用多选器，供令牌和租户运营规则复用。
class ConsoleApplicationSelector extends StatelessWidget {
  const ConsoleApplicationSelector({
    super.key,
    required this.selectedIds,
    required this.onChanged,
    required this.keyPrefix,
    this.applications = consoleCredentialApplications,
    this.label = '所属应用',
  });

  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;
  final String keyPrefix;
  final List<ConsoleCredentialApplication> applications;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '可多选',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.xs),
        Wrap(
          spacing: RuQiSpacing.xs,
          runSpacing: RuQiSpacing.xs,
          children: [
            for (final application in applications)
              FilterChip(
                key: ValueKey('$keyPrefix-${application.id}'),
                label: Text(application.name),
                selected: selectedIds.contains(application.id),
                onSelected: (selected) {
                  final next = Set<String>.of(selectedIds);
                  if (selected) {
                    next.add(application.id);
                  } else {
                    next.remove(application.id);
                  }
                  onChanged(Set.unmodifiable(next));
                },
              ),
          ],
        ),
      ],
    );
  }
}

/// 商业运营统一维护的令牌规则。
class AccessCredentialPolicy {
  const AccessCredentialPolicy({
    this.requireApprovalForCustomer = true,
    this.requireApplicationBinding = true,
    this.requireIpWhitelist = false,
    this.restrictHighRiskScopes = true,
    this.maxActiveTokensPerApplication = 3,
    this.defaultValidityDays = 90,
    this.allowPermanentTokens = true,
  });

  final bool requireApprovalForCustomer;
  final bool requireApplicationBinding;
  final bool requireIpWhitelist;
  final bool restrictHighRiskScopes;
  final int maxActiveTokensPerApplication;
  final int defaultValidityDays;
  final bool allowPermanentTokens;

  AccessCredentialPolicy copyWith({
    bool? requireApprovalForCustomer,
    bool? requireApplicationBinding,
    bool? requireIpWhitelist,
    bool? restrictHighRiskScopes,
    int? maxActiveTokensPerApplication,
    int? defaultValidityDays,
    bool? allowPermanentTokens,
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
      allowPermanentTokens: allowPermanentTokens ?? this.allowPermanentTokens,
    );
  }
}

const defaultAccessCredentialPolicy = AccessCredentialPolicy();

/// 平台 API Token 与客户侧密钥共用的访问凭证模型。
class AccessCredential {
  factory AccessCredential({
    required String id,
    required String name,
    required String localName,
    required String accessKeyId,
    required String maskedToken,
    required String scope,
    required AccessCredentialOwner owner,
    required String ownerName,
    required String status,
    required String createdAt,
    required String lastUsedAt,
    String appId = '',
    String appName = '',
    List<String> appIds = const [],
    List<String> appNames = const [],
    String auditStatus = AccessCredentialAuditStatus.approved,
    String? reviewNote,
    int validityDays = 90,
    bool permanent = false,
  }) {
    final applications = _normalizeCredentialApplications(
      appIds: appIds,
      appNames: appNames,
      fallbackId: appId,
      fallbackName: appName,
    );
    return AccessCredential._(
      id: id,
      name: name,
      localName: localName,
      accessKeyId: accessKeyId,
      maskedToken: maskedToken,
      scope: scope,
      owner: owner,
      ownerName: ownerName,
      status: status,
      createdAt: createdAt,
      lastUsedAt: lastUsedAt,
      appIds: applications.$1,
      appNames: applications.$2,
      auditStatus: auditStatus,
      reviewNote: reviewNote,
      validityDays: validityDays,
      permanent: permanent,
    );
  }

  AccessCredential._({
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
    required this.appIds,
    required this.appNames,
    required this.auditStatus,
    this.reviewNote,
    required this.validityDays,
    required this.permanent,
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

  /// 绑定的业务端应用集合；平台运营令牌可为空或为平台运营。
  final List<String> appIds;
  final List<String> appNames;

  String get appId => appIds.firstOrNull ?? '';

  String get appName => appNames.isEmpty ? '未关联应用' : appNames.join('、');

  bool hasApplication(String applicationId) {
    return appIds.contains(applicationId);
  }

  /// 是否允许使用；客户侧令牌创建后通常需要平台审核。
  String auditStatus;
  String? reviewNote;
  final int validityDays;
  final bool permanent;

  String get validityLabel => permanent ? '长期有效' : '$validityDays 天';

  bool get enabled =>
      status == '启用' && auditStatus == AccessCredentialAuditStatus.approved;

  String get tenantName {
    if (owner == AccessCredentialOwner.platform) return '';
    return ownerName.split(' · ').first;
  }
}

(List<String>, List<String>) _normalizeCredentialApplications({
  required List<String> appIds,
  required List<String> appNames,
  required String fallbackId,
  required String fallbackName,
}) {
  final ids = <String>[];
  final names = <String>[];
  final sourceIds = appIds.isNotEmpty
      ? appIds
      : fallbackId.trim().isEmpty
      ? const <String>[]
      : [fallbackId.trim()];
  final sourceNames = appNames.isNotEmpty
      ? appNames
      : fallbackName.trim().isEmpty
      ? const <String>[]
      : [fallbackName.trim()];

  for (final (index, rawId) in sourceIds.indexed) {
    final id = rawId.trim();
    if (id.isEmpty || ids.contains(id)) continue;
    ids.add(id);
    final explicitName = index < sourceNames.length
        ? sourceNames[index].trim()
        : '';
    if (explicitName.isNotEmpty) {
      names.add(explicitName);
      continue;
    }
    String resolvedName = id;
    for (final application in [
      ...consoleCredentialApplications,
      platformCredentialApplication,
    ]) {
      if (application.id == id) {
        resolvedName = application.name;
        break;
      }
    }
    names.add(resolvedName);
  }
  return (List.unmodifiable(ids), List.unmodifiable(names));
}

/// 访问凭证共享状态。平台端与业务端使用同一套模型和操作语义。
///
/// 对应关系：业务端「密钥」↔ 商业运营「令牌列表 / 令牌审核 / 令牌规则」。
/// 租户令牌必须记录所属业务端应用（可同时绑定多个应用），
/// 并按审核状态决定是否可启用；有效期支持自定义天数和长期有效。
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
              credential.hasApplication(appId) &&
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
    List<String> appIds = const [],
    List<String> appNames = const [],
    String? auditStatus,
    int? validityDays,
    bool permanent = false,
  }) {
    _sequence++;
    final suffix = (0x7000 + _sequence).toRadixString(16).padLeft(4, '0');
    final resolvedApplications = _normalizeCredentialApplications(
      appIds: appIds,
      appNames: appNames,
      fallbackId: appId,
      fallbackName: appName,
    );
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
    final resolvedPermanent = permanent && policy.allowPermanentTokens;
    final requestedValidityDays = validityDays ?? policy.defaultValidityDays;
    final resolvedValidityDays = requestedValidityDays < 1
        ? policy.defaultValidityDays
        : requestedValidityDays > 3650
        ? 3650
        : requestedValidityDays;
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
      appIds: resolvedApplications.$1,
      appNames: resolvedApplications.$2,
      auditStatus: resolvedAuditStatus,
      validityDays: resolvedValidityDays,
      permanent: resolvedPermanent,
    );
    credentials.insert(0, credential);
    activityStore.record(
      icon: Icons.vpn_key_outlined,
      title: '创建访问凭证「${credential.localName}」',
      description:
          '${credential.ownerName} · ${credential.appName} · '
          '${credential.validityLabel}',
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
    permanent: true,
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
