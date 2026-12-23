import 'package:common/common.dart';

/// app-miniapp 中可独立切换数据来源的宿主与小程序域。
enum AppMiniProgramDataDomain {
  customer('customer', '客户业务'),
  tospino('tospino', 'Tospino'),
  ats('ats', '企业直聘'),
  hr('hr', '人事'),
  merchant('merchant', '商户'),
  platform('platform', '平台管理');

  const AppMiniProgramDataDomain(this.id, this.label);

  final String id;
  final String label;
}

const appMiniProgramDataSourceDomains = <RuoQiDataSourceDomain>[
  RuoQiDataSourceDomain(id: 'customer', label: '客户业务', apiAvailable: false),
  RuoQiDataSourceDomain(
    id: 'tospino',
    label: 'Tospino',
    mockAvailable: false,
    apiAvailable: true,
  ),
  RuoQiDataSourceDomain(id: 'ats', label: '企业直聘', apiAvailable: false),
  RuoQiDataSourceDomain(
    id: 'hr',
    label: '人事',
    mockAvailable: true,
    apiAvailable: true,
  ),
  RuoQiDataSourceDomain(id: 'merchant', label: '商户', apiAvailable: false),
  RuoQiDataSourceDomain(id: 'platform', label: '平台管理', apiAvailable: false),
];

RuoQiDataSourceSelection appMiniProgramDataSourceFromEnvironment() {
  final selection = RuoQiDataSourceSelection.fromEnvironment(
    domains: appMiniProgramDataSourceDomains,
  );
  return normalizeAppMiniProgramDataSource(selection);
}

RuoQiDataSourceSelection normalizeAppMiniProgramDataSource(
  RuoQiDataSourceSelection selection,
) {
  if (selection.defaultMode.isApi ||
      selection.overrides.containsKey(AppMiniProgramDataDomain.tospino.id)) {
    return selection;
  }

  // Tospino 当前只有真实 API 实现。全局选择原型时保持其测试环境，
  // 避免默认打开后直接显示不可用。
  return selection.copyWith(
    overrides: Map.unmodifiable({
      ...selection.overrides,
      AppMiniProgramDataDomain.tospino.id: RuoQiDataSourceMode.apiTest,
    }),
  );
}

AppMiniProgramDataDomain appMiniProgramDataDomainForId(String miniProgramId) {
  return switch (miniProgramId) {
    'tospino' => AppMiniProgramDataDomain.tospino,
    'ats' => AppMiniProgramDataDomain.ats,
    'hr' => AppMiniProgramDataDomain.hr,
    'merchant' => AppMiniProgramDataDomain.merchant,
    'platform' => AppMiniProgramDataDomain.platform,
    _ => AppMiniProgramDataDomain.customer,
  };
}
