import 'package:material_ui/material_ui.dart';

/// 应用域类型：业务域承载可经营或租户协同能力，平台内部域只承载平台自身管理能力。
/// 某个业务域是否允许新租户订阅，由 [ApplicationDomainDefinition.subscriptionEnabled] 决定。
enum ApplicationDomainCategory { business, platformInternal }

extension ApplicationDomainCategoryLabel on ApplicationDomainCategory {
  String get label => switch (this) {
    ApplicationDomainCategory.business => '业务域',
    ApplicationDomainCategory.platformInternal => '平台内部域',
  };
}

/// 应用域生命周期。规划中的域可以提前登记，但不能产生真实访问。
enum ApplicationDomainLifecycle { active, planned }

extension ApplicationDomainLifecycleLabel on ApplicationDomainLifecycle {
  String get label => switch (this) {
    ApplicationDomainLifecycle.active => '启用中',
    ApplicationDomainLifecycle.planned => '规划中',
  };
}

/// 门户对应的账号、权限和入驻边界，与后端 portal_type 保持一致。
enum PortalAccessBoundary { platform, member, team }

extension PortalAccessBoundaryLabel on PortalAccessBoundary {
  String get label => switch (this) {
    PortalAccessBoundary.platform => '平台管理',
    PortalAccessBoundary.member => '会员端',
    PortalAccessBoundary.team => '团队端',
  };

  String get description => switch (this) {
    PortalAccessBoundary.platform => '中台专用，管理平台级资源',
    PortalAccessBoundary.member => '会员身份，直接关联租户与门户',
    PortalAccessBoundary.team => '团队身份，通过团队角色获得权限',
  };
}

/// 门户的运行时客户端类型，与后端 client_type 保持一致。
enum PortalClientType { web, h5, pda, app, miniProgram }

extension PortalClientTypeLabel on PortalClientType {
  String get label => switch (this) {
    PortalClientType.web => 'Web',
    PortalClientType.h5 => 'H5',
    PortalClientType.pda => 'PDA',
    PortalClientType.app => 'App',
    PortalClientType.miniProgram => '小程序',
  };

  String get code => switch (this) {
    PortalClientType.web => 'web',
    PortalClientType.h5 => 'h5',
    PortalClientType.pda => 'pda',
    PortalClientType.app => 'app',
    PortalClientType.miniProgram => 'miniapp',
  };
}

/// 一个应用域 / 系统。
///
/// 示例：仓储域（WMS）下可以有 WMS 管理后台、货主后台和 PDA。
class ApplicationDomainDefinition {
  const ApplicationDomainDefinition({
    required this.code,
    required this.title,
    required this.systemName,
    required this.description,
    required this.icon,
    required this.category,
    required this.isBuiltIn,
    required this.lifecycle,
    required this.subscriptionEnabled,
    required this.accessEnabled,
    required this.sortNo,
  });

  final String code;
  final String title;
  final String systemName;
  final String description;
  final IconData icon;
  final ApplicationDomainCategory category;
  final bool isBuiltIn;
  final ApplicationDomainLifecycle lifecycle;
  final bool subscriptionEnabled;
  final bool accessEnabled;
  final int sortNo;

  /// 平台域和租户域是控制平面，不允许作为商品发布到应用市场。
  bool get canPublishToMarket {
    return category == ApplicationDomainCategory.business && code != 'tenant';
  }

  /// 平台内部域只允许平台运营账号访问，不属于租户可访问范围。
  bool get platformOnly =>
      category == ApplicationDomainCategory.platformInternal;

  ApplicationDomainDefinition copyWith({
    String? title,
    String? systemName,
    String? description,
    IconData? icon,
    ApplicationDomainCategory? category,
    bool? isBuiltIn,
    ApplicationDomainLifecycle? lifecycle,
    bool? subscriptionEnabled,
    bool? accessEnabled,
    int? sortNo,
  }) {
    return ApplicationDomainDefinition(
      code: code,
      title: title ?? this.title,
      systemName: systemName ?? this.systemName,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      category: category ?? this.category,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
      lifecycle: lifecycle ?? this.lifecycle,
      subscriptionEnabled: subscriptionEnabled ?? this.subscriptionEnabled,
      accessEnabled: accessEnabled ?? this.accessEnabled,
      sortNo: sortNo ?? this.sortNo,
    );
  }
}

/// 应用域下的一个门户或端。
class ApplicationPortalDefinition {
  const ApplicationPortalDefinition({
    required this.code,
    required this.domainCode,
    required this.name,
    required this.description,
    required this.accessBoundary,
    required this.clientType,
    required this.enabled,
    required this.isBuiltIn,
  });

  final String code;
  final String domainCode;
  final String name;
  final String description;
  final PortalAccessBoundary accessBoundary;
  final PortalClientType clientType;
  final bool enabled;
  final bool isBuiltIn;

  ApplicationPortalDefinition copyWith({
    String? domainCode,
    String? name,
    String? description,
    PortalAccessBoundary? accessBoundary,
    PortalClientType? clientType,
    bool? enabled,
    bool? isBuiltIn,
  }) {
    return ApplicationPortalDefinition(
      code: code,
      domainCode: domainCode ?? this.domainCode,
      name: name ?? this.name,
      description: description ?? this.description,
      accessBoundary: accessBoundary ?? this.accessBoundary,
      clientType: clientType ?? this.clientType,
      enabled: enabled ?? this.enabled,
      isBuiltIn: isBuiltIn ?? this.isBuiltIn,
    );
  }
}

/// 应用域和门户的内存目录。
///
/// 当前页面处于原型阶段，由系统管理对话框持有一个实例，供“域列表”和
/// “门户与端”共享同一份变更；接入接口后可替换为 API Controller。
class DomainCatalogStore extends ChangeNotifier {
  DomainCatalogStore.seed()
    : _domains = [...seedDomains],
      _portals = [...seedPortals];

  final List<ApplicationDomainDefinition> _domains;
  final List<ApplicationPortalDefinition> _portals;

  List<ApplicationDomainDefinition> get domains {
    final sorted = [..._domains]
      ..sort((left, right) => left.sortNo.compareTo(right.sortNo));
    return List.unmodifiable(sorted);
  }

  List<ApplicationPortalDefinition> get portals {
    final domainOrder = {
      for (final domain in _domains) domain.code: domain.sortNo,
    };
    final sorted = [..._portals]
      ..sort((left, right) {
        final domainCompare = (domainOrder[left.domainCode] ?? 9999).compareTo(
          domainOrder[right.domainCode] ?? 9999,
        );
        if (domainCompare != 0) return domainCompare;
        return left.name.compareTo(right.name);
      });
    return List.unmodifiable(sorted);
  }

  ApplicationDomainDefinition? domainByCode(String code) {
    for (final domain in _domains) {
      if (domain.code == code) return domain;
    }
    return null;
  }

  List<ApplicationPortalDefinition> portalsForDomain(String domainCode) {
    return [
      for (final portal in portals)
        if (portal.domainCode == domainCode) portal,
    ];
  }

  bool containsDomainCode(String code) {
    return _domains.any((domain) => domain.code == code);
  }

  bool containsPortalCode(String domainCode, String code) {
    return _portals.any(
      (portal) => portal.domainCode == domainCode && portal.code == code,
    );
  }

  void addDomain(ApplicationDomainDefinition domain) {
    _domains.add(domain);
    notifyListeners();
  }

  void replaceDomain(ApplicationDomainDefinition domain) {
    final index = _domains.indexWhere((item) => item.code == domain.code);
    if (index < 0) return;
    final current = _domains[index];
    _domains[index] = current.isBuiltIn
        ? domain.copyWith(
            category: current.category,
            isBuiltIn: true,
            lifecycle: ApplicationDomainLifecycle.active,
            subscriptionEnabled: false,
            accessEnabled: false,
          )
        : domain;
    notifyListeners();
  }

  void addPortal(ApplicationPortalDefinition portal) {
    _portals.add(portal);
    notifyListeners();
  }

  void replacePortal(ApplicationPortalDefinition portal) {
    final index = _portals.indexWhere(
      (item) =>
          item.domainCode == portal.domainCode && item.code == portal.code,
    );
    if (index < 0) return;
    final current = _portals[index];
    _portals[index] = current.isBuiltIn
        ? portal.copyWith(enabled: true, isBuiltIn: true)
        : portal;
    notifyListeners();
  }
}

const seedDomains = <ApplicationDomainDefinition>[
  ApplicationDomainDefinition(
    code: 'tenant',
    title: '租户域',
    systemName: 'Tenant',
    description: '租户自助工作台、团队协作、订阅计费，以及平台侧客户运营能力。',
    icon: Icons.business_center_outlined,
    category: ApplicationDomainCategory.business,
    isBuiltIn: false,
    lifecycle: ApplicationDomainLifecycle.active,
    subscriptionEnabled: false,
    accessEnabled: true,
    sortNo: 5,
  ),
  ApplicationDomainDefinition(
    code: 'wms',
    title: '仓储域',
    systemName: 'WMS',
    description: '仓储作业、库存、仓库配置与货主协同能力。',
    icon: Icons.warehouse_outlined,
    category: ApplicationDomainCategory.business,
    isBuiltIn: false,
    lifecycle: ApplicationDomainLifecycle.active,
    subscriptionEnabled: true,
    accessEnabled: true,
    sortNo: 10,
  ),
  ApplicationDomainDefinition(
    code: 'mall',
    title: '电商域',
    systemName: 'Mall',
    description: '平台运营、店铺经营与消费者购物能力。',
    icon: Icons.storefront_outlined,
    category: ApplicationDomainCategory.business,
    isBuiltIn: false,
    lifecycle: ApplicationDomainLifecycle.active,
    subscriptionEnabled: true,
    accessEnabled: true,
    sortNo: 20,
  ),
  ApplicationDomainDefinition(
    code: 'tms',
    title: '运输域',
    systemName: 'TMS',
    description: '运输调度、运单履约与司机协同能力。',
    icon: Icons.local_shipping_outlined,
    category: ApplicationDomainCategory.business,
    isBuiltIn: false,
    lifecycle: ApplicationDomainLifecycle.active,
    subscriptionEnabled: true,
    accessEnabled: true,
    sortNo: 30,
  ),
  ApplicationDomainDefinition(
    code: 'erp',
    title: '企业协同域',
    systemName: 'ERP',
    description: '订单、商品与供应链协同管理能力。',
    icon: Icons.account_tree_outlined,
    category: ApplicationDomainCategory.business,
    isBuiltIn: false,
    lifecycle: ApplicationDomainLifecycle.active,
    subscriptionEnabled: true,
    accessEnabled: true,
    sortNo: 25,
  ),
  ApplicationDomainDefinition(
    code: 'platform',
    title: '平台域',
    systemName: 'Platform',
    description: '系统全局配置、用户、权限、菜单与平台基础设施。',
    icon: Icons.admin_panel_settings_outlined,
    category: ApplicationDomainCategory.platformInternal,
    isBuiltIn: true,
    lifecycle: ApplicationDomainLifecycle.active,
    subscriptionEnabled: false,
    accessEnabled: false,
    sortNo: 100,
  ),
];

const seedPortals = <ApplicationPortalDefinition>[
  ApplicationPortalDefinition(
    code: 'tenant_workbench',
    domainCode: 'tenant',
    name: '租户工作台',
    description: 'business-pc 登录后的默认入口，面向当前登录租户。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'tenant_operations',
    domainCode: 'tenant',
    name: '商业运营',
    description: '平台侧管理全部租户、订阅、计费与准入。',
    accessBoundary: PortalAccessBoundary.platform,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'wms_admin',
    domainCode: 'wms',
    name: 'WMS 管理后台',
    description: '仓储运营与仓库配置入口。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'wms_owner',
    domainCode: 'wms',
    name: 'WMS 货主后台',
    description: '货主下单、库存查询与货权管理入口。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'wms_pda',
    domainCode: 'wms',
    name: 'WMS-PDA',
    description: '仓库现场扫码、收货、上架与拣货入口。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.pda,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'mall_admin',
    domainCode: 'mall',
    name: 'Mall 平台运营端',
    description: '商城平台运营与管理入口。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'mall_buyer',
    domainCode: 'mall',
    name: 'Mall 买家端',
    description: '消费者浏览、下单与售后入口。',
    accessBoundary: PortalAccessBoundary.member,
    clientType: PortalClientType.h5,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'mall_seller',
    domainCode: 'mall',
    name: 'Mall 店铺端',
    description: '商家店铺经营与订单处理入口。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
  ApplicationPortalDefinition(
    code: 'platform_admin',
    domainCode: 'platform',
    name: '系统管理',
    description: '平台运营账号使用的系统全局管理入口。',
    accessBoundary: PortalAccessBoundary.platform,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: true,
  ),
  ApplicationPortalDefinition(
    code: 'erp_admin',
    domainCode: 'erp',
    name: 'ERP 管理后台',
    description: '订单、商品与供应链协同管理入口。',
    accessBoundary: PortalAccessBoundary.team,
    clientType: PortalClientType.web,
    enabled: true,
    isBuiltIn: false,
  ),
];
