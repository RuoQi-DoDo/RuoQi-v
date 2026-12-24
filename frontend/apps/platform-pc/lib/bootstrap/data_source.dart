import 'package:common/common.dart';

/// platform-pc 中可独立切换数据来源的业务域。
enum PlatformDataDomain {
  console('console', '账户与团队'),
  system('system', '系统管理'),
  operations('operations', '客户运营'),
  wms('wms', 'WMS 管理');

  const PlatformDataDomain(this.id, this.label);

  final String id;
  final String label;
}

const platformDataSourceDomains = <RuoQiDataSourceDomain>[
  RuoQiDataSourceDomain(id: 'console', label: '账户与团队', apiAvailable: false),
  RuoQiDataSourceDomain(id: 'system', label: '系统管理', apiAvailable: false),
  RuoQiDataSourceDomain(id: 'operations', label: '客户运营', apiAvailable: false),
  RuoQiDataSourceDomain(id: 'wms', label: 'WMS 管理', apiAvailable: false),
];

RuoQiDataSourceSelection platformDataSourceFromEnvironment() {
  return RuoQiDataSourceSelection.fromEnvironment(
    domains: platformDataSourceDomains,
  );
}
