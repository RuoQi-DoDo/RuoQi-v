/// 汇率渠道数据源状态。
class ExchangeRateChannelInfo {
  const ExchangeRateChannelInfo({
    required this.code,
    required this.provider,
    required this.name,
    required this.homepage,
    required this.dataUrl,
    required this.currentVersion,
    required this.latestVersion,
    required this.rateCount,
    required this.status,
    required this.lastSyncedAt,
    required this.lastCheckedAt,
    required this.lastError,
    this.isActive = false,
  });

  final String code;
  final String provider;
  final String name;
  final String homepage;
  final String dataUrl;
  final String currentVersion;
  final String latestVersion;
  final int rateCount;
  final int status;
  final String lastSyncedAt;
  final String lastCheckedAt;
  final String lastError;
  final bool isActive;

  bool get hasUpdate =>
      latestVersion.isNotEmpty && latestVersion != currentVersion;

  ExchangeRateChannelInfo copyWith({
    String? currentVersion,
    String? latestVersion,
    int? rateCount,
    int? status,
    String? lastSyncedAt,
    String? lastCheckedAt,
    String? lastError,
    bool? isActive,
  }) {
    return ExchangeRateChannelInfo(
      code: code,
      provider: provider,
      name: name,
      homepage: homepage,
      dataUrl: dataUrl,
      currentVersion: currentVersion ?? this.currentVersion,
      latestVersion: latestVersion ?? this.latestVersion,
      rateCount: rateCount ?? this.rateCount,
      status: status ?? this.status,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastError: lastError ?? this.lastError,
      isActive: isActive ?? this.isActive,
    );
  }
}

const xeExchangeRateChannel = ExchangeRateChannelInfo(
  code: 'xe',
  provider: 'xe',
  name: 'Xe Currency Data',
  homepage: 'https://www.xe.com',
  dataUrl: 'https://www.xe.com/currencytables/',
  currentVersion: '2026.12.27',
  latestVersion: '',
  rateCount: 125,
  status: 1,
  lastSyncedAt: '2026-12-27 09:30:00',
  lastCheckedAt: '',
  lastError: '',
  isActive: true,
);

const ecbExchangeRateChannel = ExchangeRateChannelInfo(
  code: 'ecb',
  provider: 'ecb',
  name: '欧洲央行参考汇率',
  homepage: 'https://www.ecb.europa.eu/stats/eurofxref/',
  dataUrl: 'https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml',
  currentVersion: '2026.12.26',
  latestVersion: '',
  rateCount: 42,
  status: 1,
  lastSyncedAt: '2026-12-26 16:00:00',
  lastCheckedAt: '',
  lastError: '',
  isActive: false,
);

const defaultExchangeRateChannels = [
  xeExchangeRateChannel,
  ecbExchangeRateChannel,
];
