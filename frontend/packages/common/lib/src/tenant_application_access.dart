/// 业务端应用订阅的访问模式。
enum TenantApplicationAccessType {
  /// 需要提交企业资料并经过平台准入审核。
  platformReview,

  /// 用户确认授权范围后即可使用，不进入平台审核队列。
  userAuthorization,
}

/// 应用访问策略。业务端应用市场与平台商业运营共用的唯一判断依据。
class TenantApplicationAccessPolicy {
  const TenantApplicationAccessPolicy({
    required this.id,
    required this.name,
    required this.accessType,
    this.authorizationScopes = const [],
  });

  final String id;
  final String name;
  final TenantApplicationAccessType accessType;

  /// 用户授权模式下展示给租户的授权范围。
  final List<String> authorizationScopes;

  bool get requiresPlatformReview =>
      accessType == TenantApplicationAccessType.platformReview;

  bool get usesUserAuthorization =>
      accessType == TenantApplicationAccessType.userAuthorization;

  String get accessTypeLabel => requiresPlatformReview ? '平台审核' : '用户授权';
}

const tenantApplicationAccessPolicies = <TenantApplicationAccessPolicy>[
  TenantApplicationAccessPolicy(
    id: 'tospinomall',
    name: 'TospinoMall',
    accessType: TenantApplicationAccessType.userAuthorization,
    authorizationScopes: ['读取店铺基础信息', '同步商品与库存', '读取订单与售后数据'],
  ),
  TenantApplicationAccessPolicy(
    id: 'toswms',
    name: 'TosWMS',
    accessType: TenantApplicationAccessType.platformReview,
  ),
  TenantApplicationAccessPolicy(
    id: 'toserp',
    name: 'TosERP',
    accessType: TenantApplicationAccessType.platformReview,
  ),
  TenantApplicationAccessPolicy(
    id: 'tos-express',
    name: 'Tos 快递',
    accessType: TenantApplicationAccessType.platformReview,
  ),
];

TenantApplicationAccessPolicy? tenantApplicationAccessPolicyById(String id) {
  for (final policy in tenantApplicationAccessPolicies) {
    if (policy.id == id) return policy;
  }
  return null;
}

List<TenantApplicationAccessPolicy> get platformReviewTenantApplications {
  return tenantApplicationAccessPolicies
      .where((policy) => policy.requiresPlatformReview)
      .toList(growable: false);
}
