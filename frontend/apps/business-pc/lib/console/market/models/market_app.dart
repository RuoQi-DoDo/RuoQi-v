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
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.status,
    required this.applicationFields,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final String status;
  final List<MarketApplicationField> applicationFields;

  bool get authorized => status == '已订阅';

  TenantApplicationAccessPolicy? get accessPolicy {
    return tenantApplicationAccessPolicyById(id);
  }

  TenantApplicationAccessType get accessType {
    return accessPolicy?.accessType ??
        TenantApplicationAccessType.platformReview;
  }

  bool get requiresPlatformReview {
    return accessType == TenantApplicationAccessType.platformReview;
  }

  bool get usesUserAuthorization {
    return accessType == TenantApplicationAccessType.userAuthorization;
  }

  String get accessTypeLabel => requiresPlatformReview ? '平台审核' : '用户授权';

  List<String> get authorizationScopes {
    return accessPolicy?.authorizationScopes ?? const [];
  }
}

const marketApps = <MarketApp>[
  MarketApp(
    id: 'tospinomall',
    name: 'TospinoMall',
    description: '面向跨境商家的店铺与站点经营平台',
    icon: Icons.storefront_rounded,
    color: Color(0xFFDB2777),
    status: '已订阅',
    applicationFields: [
      MarketApplicationField(label: '合作站点', initialValue: 'Ghana'),
      MarketApplicationField(label: '主营类目', initialValue: '家居 / 日用百货'),
    ],
  ),
  MarketApp(
    id: 'toswms',
    name: 'TosWMS',
    description: '仓储、库存与出入库操作中心',
    icon: Icons.warehouse_outlined,
    color: Color(0xFFEA580C),
    status: '已订阅',
    applicationFields: [
      MarketApplicationField(label: '仓储面积', initialValue: '1,200㎡'),
      MarketApplicationField(label: '服务区域', initialValue: 'Accra'),
    ],
  ),
  MarketApp(
    id: 'toserp',
    name: 'TosERP',
    description: '订单、商品与供应链协同管理',
    icon: Icons.inventory_2_outlined,
    color: Color(0xFF4F46E5),
    status: '可订阅',
    applicationFields: [
      MarketApplicationField(label: '日均订单', initialValue: '800 单'),
      MarketApplicationField(label: '对接系统', initialValue: 'TosERP'),
    ],
  ),
  MarketApp(
    id: 'tos-express',
    name: 'Tos 快递',
    description: '物流轨迹与配送运单管理',
    icon: Icons.local_shipping_outlined,
    color: Color(0xFFD97706),
    status: '可订阅',
    applicationFields: [
      MarketApplicationField(label: '配送区域', initialValue: 'Greater Accra'),
      MarketApplicationField(label: '日均单量', initialValue: '300 单'),
    ],
  ),
];
