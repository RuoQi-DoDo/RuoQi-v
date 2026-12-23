import 'package:common/common.dart';

/// business-pc 中可独立切换数据来源的业务域。
enum BusinessDataDomain {
  console('console', '账户与团队'),
  merchant('merchant', 'TMS 商家'),
  tosAdvertiser('tos-advertiser', 'TOS 广告主'),
  tosStore('tos-store', 'TOS 店铺');

  const BusinessDataDomain(this.id, this.label);

  final String id;
  final String label;
}

const businessDataSourceDomains = <RuoQiDataSourceDomain>[
  RuoQiDataSourceDomain(id: 'console', label: '账户与团队', apiAvailable: false),
  RuoQiDataSourceDomain(id: 'merchant', label: 'TMS 商家', apiAvailable: false),
  RuoQiDataSourceDomain(
    id: 'tos-advertiser',
    label: 'TOS 广告主',
    apiAvailable: false,
  ),
  RuoQiDataSourceDomain(id: 'tos-store', label: 'TOS 店铺', apiAvailable: false),
];

RuoQiDataSourceSelection businessDataSourceFromEnvironment() {
  return RuoQiDataSourceSelection.fromEnvironment(
    domains: businessDataSourceDomains,
  );
}

BusinessDataDomain businessDataDomainForAppId(String appId) {
  return switch (appId) {
    'merchant' || 'tms-merchant' => BusinessDataDomain.merchant,
    'tos-advertiser' => BusinessDataDomain.tosAdvertiser,
    'tos-store' => BusinessDataDomain.tosStore,
    _ => BusinessDataDomain.console,
  };
}
