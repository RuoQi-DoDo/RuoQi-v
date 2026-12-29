import 'package:flutter/foundation.dart';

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
    required this.domainCode,
    required this.domainName,
    required this.name,
    required this.description,
    required this.accessType,
    this.published = true,
    this.authorizationScopes = const [],
  });

  final String id;

  /// 发布到应用市场的来源应用域编码；门户不参与市场发布。
  final String domainCode;
  final String domainName;
  final String name;
  final String description;
  final TenantApplicationAccessType accessType;
  final bool published;

  /// 用户授权模式下展示给租户的授权范围。
  final List<String> authorizationScopes;

  bool get requiresPlatformReview =>
      accessType == TenantApplicationAccessType.platformReview;

  bool get usesUserAuthorization =>
      accessType == TenantApplicationAccessType.userAuthorization;

  String get accessTypeLabel => requiresPlatformReview ? '平台审核' : '用户授权';

  TenantApplicationAccessPolicy copyWith({
    String? name,
    String? domainName,
    String? description,
    TenantApplicationAccessType? accessType,
    bool? published,
    List<String>? authorizationScopes,
  }) {
    return TenantApplicationAccessPolicy(
      id: id,
      domainCode: domainCode,
      domainName: domainName ?? this.domainName,
      name: name ?? this.name,
      description: description ?? this.description,
      accessType: accessType ?? this.accessType,
      published: published ?? this.published,
      authorizationScopes: authorizationScopes ?? this.authorizationScopes,
    );
  }
}

const tenantApplicationAccessPolicies = <TenantApplicationAccessPolicy>[
  TenantApplicationAccessPolicy(
    id: 'tospinomall',
    domainCode: 'mall',
    domainName: '电商域',
    name: 'TospinoMall',
    description: '面向跨境商家的店铺与站点经营平台',
    accessType: TenantApplicationAccessType.userAuthorization,
    authorizationScopes: ['读取店铺基础信息', '同步商品与库存', '读取订单与售后数据'],
  ),
  TenantApplicationAccessPolicy(
    id: 'toswms',
    domainCode: 'wms',
    domainName: '仓储域',
    name: 'TosWMS',
    description: '仓储、库存与出入库操作中心',
    accessType: TenantApplicationAccessType.platformReview,
  ),
  TenantApplicationAccessPolicy(
    id: 'toserp',
    domainCode: 'erp',
    domainName: '企业协同域',
    name: 'TosERP',
    description: '订单、商品与供应链协同管理',
    accessType: TenantApplicationAccessType.platformReview,
  ),
  TenantApplicationAccessPolicy(
    id: 'tos-express',
    domainCode: 'tms',
    domainName: '运输域',
    name: 'Tos 快递',
    description: '物流轨迹与配送运单管理',
    accessType: TenantApplicationAccessType.platformReview,
  ),
];

/// 应用市场发布规则。商品是否可进入市场仍由来源应用域状态和访问模式决定。
class TenantApplicationMarketRules {
  const TenantApplicationMarketRules({
    this.requireActiveDomain = true,
    this.requireAuthorizationScopes = true,
    this.blockSubscriptionAfterUnpublish = true,
    this.requireQualificationReview = true,
  });

  final bool requireActiveDomain;
  final bool requireAuthorizationScopes;
  final bool blockSubscriptionAfterUnpublish;
  final bool requireQualificationReview;

  TenantApplicationMarketRules copyWith({
    bool? requireActiveDomain,
    bool? requireAuthorizationScopes,
    bool? blockSubscriptionAfterUnpublish,
    bool? requireQualificationReview,
  }) {
    return TenantApplicationMarketRules(
      requireActiveDomain: requireActiveDomain ?? this.requireActiveDomain,
      requireAuthorizationScopes:
          requireAuthorizationScopes ?? this.requireAuthorizationScopes,
      blockSubscriptionAfterUnpublish:
          blockSubscriptionAfterUnpublish ??
          this.blockSubscriptionAfterUnpublish,
      requireQualificationReview:
          requireQualificationReview ?? this.requireQualificationReview,
    );
  }
}

/// 业务端应用市场与平台商业运营共用的可变目录。
///
/// 当前为原型共享状态，接入接口后由服务端 `pf_market_listing` 承载。
class TenantApplicationMarketStore extends ChangeNotifier {
  TenantApplicationMarketStore.seed({
    List<TenantApplicationAccessPolicy> items = tenantApplicationAccessPolicies,
  }) : _items = [...items];

  static final TenantApplicationMarketStore shared =
      TenantApplicationMarketStore.seed();

  final List<TenantApplicationAccessPolicy> _items;
  TenantApplicationMarketRules _rules = const TenantApplicationMarketRules();

  List<TenantApplicationAccessPolicy> get items => List.unmodifiable(_items);

  List<TenantApplicationAccessPolicy> get publishedItems => [
    for (final item in _items)
      if (item.published) item,
  ];

  TenantApplicationMarketRules get rules => _rules;

  TenantApplicationAccessPolicy? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  TenantApplicationAccessPolicy? byDomainCode(String domainCode) {
    for (final item in _items) {
      if (item.domainCode == domainCode) return item;
    }
    return null;
  }

  void updatePolicy(TenantApplicationAccessPolicy policy) {
    final index = _items.indexWhere((item) => item.id == policy.id);
    if (index < 0) return;
    _items[index] = policy;
    notifyListeners();
  }

  void setPublished(String id, bool published) {
    final current = byId(id);
    if (current == null) return;
    updatePolicy(current.copyWith(published: published));
  }

  void updateRules(TenantApplicationMarketRules rules) {
    _rules = rules;
    notifyListeners();
  }

  void reset() {
    _items
      ..clear()
      ..addAll(tenantApplicationAccessPolicies);
    _rules = const TenantApplicationMarketRules();
    notifyListeners();
  }
}

TenantApplicationAccessPolicy? tenantApplicationAccessPolicyById(String id) {
  return TenantApplicationMarketStore.shared.byId(id);
}

List<TenantApplicationAccessPolicy> get publishedTenantApplicationPolicies {
  return TenantApplicationMarketStore.shared.publishedItems;
}

TenantApplicationAccessPolicy? tenantApplicationPolicyForDomain(
  String domainCode,
) {
  return TenantApplicationMarketStore.shared.byDomainCode(domainCode);
}

TenantApplicationAccessPolicy? publishedTenantApplicationPolicyForDomain(
  String domainCode,
) {
  final policy = tenantApplicationPolicyForDomain(domainCode);
  if (policy != null && policy.published) {
    return policy;
  }
  return null;
}

List<TenantApplicationAccessPolicy> get platformReviewTenantApplications {
  return publishedTenantApplicationPolicies
      .where((policy) => policy.requiresPlatformReview)
      .toList(growable: false);
}
