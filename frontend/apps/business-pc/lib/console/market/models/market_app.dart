import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

class MarketApplicationField {
  const MarketApplicationField({
    required this.label,
    required this.initialValue,
  });

  final String label;
  final String initialValue;
}

class MarketApp {
  const MarketApp({
    required this.policy,
    required this.icon,
    required this.color,
    required this.status,
    required this.applicationFields,
  });

  final TenantApplicationAccessPolicy policy;
  final IconData icon;
  final Color color;
  final String status;
  final List<MarketApplicationField> applicationFields;

  String get id => policy.id;
  String get name => policy.name;
  String get description => policy.description;
  bool get authorized => status == '已订阅';

  String get domainCode => policy.domainCode;

  TenantApplicationAccessPolicy? get accessPolicy => policy;

  TenantApplicationAccessType get accessType {
    return policy.accessType;
  }

  bool get requiresPlatformReview {
    return accessType == TenantApplicationAccessType.platformReview;
  }

  bool get usesUserAuthorization {
    return accessType == TenantApplicationAccessType.userAuthorization;
  }

  String get accessTypeLabel => requiresPlatformReview ? '平台审核' : '用户授权';

  List<String> get authorizationScopes {
    return policy.authorizationScopes;
  }
}

class _MarketVisualConfig {
  const _MarketVisualConfig({
    required this.icon,
    required this.color,
    required this.status,
    required this.applicationFields,
  });

  final IconData icon;
  final Color color;
  final String status;
  final List<MarketApplicationField> applicationFields;
}

const _marketVisuals = <String, _MarketVisualConfig>{
  'tospinomall': _MarketVisualConfig(
    icon: Icons.storefront_rounded,
    color: Color(0xFFDB2777),
    status: '已订阅',
    applicationFields: [
      MarketApplicationField(label: '合作站点', initialValue: 'Ghana'),
      MarketApplicationField(label: '主营类目', initialValue: '家居 / 日用百货'),
    ],
  ),
  'toswms': _MarketVisualConfig(
    icon: Icons.warehouse_outlined,
    color: Color(0xFFEA580C),
    status: '已订阅',
    applicationFields: [
      MarketApplicationField(label: '仓储面积', initialValue: '1,200㎡'),
      MarketApplicationField(label: '服务区域', initialValue: 'Accra'),
    ],
  ),
  'toserp': _MarketVisualConfig(
    icon: Icons.inventory_2_outlined,
    color: Color(0xFF4F46E5),
    status: '可订阅',
    applicationFields: [
      MarketApplicationField(label: '日均订单', initialValue: '800 单'),
      MarketApplicationField(label: '对接系统', initialValue: 'TosERP'),
    ],
  ),
  'tos-express': _MarketVisualConfig(
    icon: Icons.local_shipping_outlined,
    color: Color(0xFFD97706),
    status: '可订阅',
    applicationFields: [
      MarketApplicationField(label: '配送区域', initialValue: 'Greater Accra'),
      MarketApplicationField(label: '日均单量', initialValue: '300 单'),
    ],
  ),
};

/// 应用市场商品只来自已发布的应用域策略，不直接读取任何门户。
List<MarketApp> buildMarketApps(
  Iterable<TenantApplicationAccessPolicy> policies,
) {
  return [
    for (final policy in policies)
      MarketApp(
        policy: policy,
        icon: _marketVisuals[policy.id]!.icon,
        color: _marketVisuals[policy.id]!.color,
        status: _marketVisuals[policy.id]!.status,
        applicationFields: _marketVisuals[policy.id]!.applicationFields,
      ),
  ];
}

List<MarketApp> get marketApps {
  return buildMarketApps(TenantApplicationMarketStore.shared.publishedItems);
}
