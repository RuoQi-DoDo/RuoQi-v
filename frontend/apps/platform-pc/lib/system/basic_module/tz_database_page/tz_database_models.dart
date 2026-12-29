/// 时区数据库条目。
class TzDatabaseEntry {
  const TzDatabaseEntry({
    required this.sort,
    required this.zoneId,
    required this.offset,
    required this.dst,
    required this.city,
  });

  final int sort;
  final String zoneId;
  final String offset;
  final String dst;
  final String city;
}

/// 时区渠道的数据源状态。
class TzDataSourceInfo {
  const TzDataSourceInfo({
    required this.code,
    required this.name,
    required this.homepage,
    required this.dataUrl,
    required this.currentVersion,
    required this.latestVersion,
    required this.timezoneCount,
    required this.status,
    required this.lastSyncedAt,
    required this.lastCheckedAt,
    required this.lastError,
    this.provider = 'iana',
    this.isActive = true,
  });

  final String code;
  final String provider;
  final String name;
  final String homepage;
  final String dataUrl;
  final String currentVersion;
  final String latestVersion;
  final int timezoneCount;
  final int status;
  final String lastSyncedAt;
  final String lastCheckedAt;
  final String lastError;
  final bool isActive;

  bool get hasUpdate =>
      latestVersion.isNotEmpty && latestVersion != currentVersion;

  TzDataSourceInfo copyWith({
    String? homepage,
    String? dataUrl,
    String? currentVersion,
    String? latestVersion,
    int? timezoneCount,
    int? status,
    String? lastSyncedAt,
    String? lastCheckedAt,
    String? lastError,
    String? provider,
    bool? isActive,
  }) {
    return TzDataSourceInfo(
      code: code,
      provider: provider ?? this.provider,
      name: name,
      homepage: homepage ?? this.homepage,
      dataUrl: dataUrl ?? this.dataUrl,
      currentVersion: currentVersion ?? this.currentVersion,
      latestVersion: latestVersion ?? this.latestVersion,
      timezoneCount: timezoneCount ?? this.timezoneCount,
      status: status ?? this.status,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastCheckedAt: lastCheckedAt ?? this.lastCheckedAt,
      lastError: lastError ?? this.lastError,
      isActive: isActive ?? this.isActive,
    );
  }
}

const defaultTzDataSource = TzDataSourceInfo(
  code: 'iana_tzdb',
  provider: 'iana',
  name: 'IANA Time Zone Database',
  homepage: 'https://www.iana.org/time-zones',
  dataUrl: 'https://data.iana.org/time-zones/tzdata-latest.tar.gz',
  currentVersion: '2026d',
  latestVersion: '',
  timezoneCount: 13,
  status: 1,
  lastSyncedAt: '2026-09-11 12:00:00',
  lastCheckedAt: '',
  lastError: '',
  isActive: true,
);

const defaultTzMirrorSource = TzDataSourceInfo(
  code: 'iana_mirror',
  provider: 'iana',
  name: '企业内网 IANA 镜像',
  homepage: 'https://mirror.example.com/time-zones',
  dataUrl: 'https://mirror.example.com/time-zones/tzdata-latest.tar.gz',
  currentVersion: '2026b',
  latestVersion: '',
  timezoneCount: 13,
  status: 1,
  lastSyncedAt: '2026-06-01 09:30:00',
  lastCheckedAt: '',
  lastError: '',
  isActive: false,
);

const defaultTzDataSources = [defaultTzDataSource, defaultTzMirrorSource];

const tzDatabaseEntries = [
  TzDatabaseEntry(
    sort: 1,
    zoneId: 'Europe/London',
    offset: 'UTC+00:00',
    dst: '无',
    city: '伦敦',
  ),
  TzDatabaseEntry(
    sort: 2,
    zoneId: 'Asia/Shanghai',
    offset: 'UTC+08:00',
    dst: '无',
    city: '北京 / 上海',
  ),
  TzDatabaseEntry(
    sort: 3,
    zoneId: 'America/New_York',
    offset: 'UTC-05:00',
    dst: '无',
    city: '纽约',
  ),
  TzDatabaseEntry(
    sort: 4,
    zoneId: 'Europe/Berlin',
    offset: 'UTC+01:00',
    dst: '无',
    city: '柏林',
  ),
  TzDatabaseEntry(
    sort: 5,
    zoneId: 'Asia/Tokyo',
    offset: 'UTC+09:00',
    dst: '无',
    city: '东京',
  ),
  TzDatabaseEntry(
    sort: 6,
    zoneId: 'Asia/Kolkata',
    offset: 'UTC+05:30',
    dst: '无',
    city: '新德里 / 孟买',
  ),
  TzDatabaseEntry(
    sort: 7,
    zoneId: 'Australia/Sydney',
    offset: 'UTC+11:00',
    dst: '夏令时（UTC+11:00）',
    city: '悉尼',
  ),
  TzDatabaseEntry(
    sort: 8,
    zoneId: 'America/Los_Angeles',
    offset: 'UTC-08:00',
    dst: '无',
    city: '洛杉矶',
  ),
  TzDatabaseEntry(
    sort: 9,
    zoneId: 'America/Sao_Paulo',
    offset: 'UTC-03:00',
    dst: '无',
    city: '圣保罗',
  ),
  TzDatabaseEntry(
    sort: 10,
    zoneId: 'Asia/Dubai',
    offset: 'UTC+04:00',
    dst: '无',
    city: '迪拜',
  ),
  TzDatabaseEntry(
    sort: 11,
    zoneId: 'Pacific/Auckland',
    offset: 'UTC+13:00',
    dst: '夏令时（UTC+13:00）',
    city: '奥克兰',
  ),
  TzDatabaseEntry(
    sort: 12,
    zoneId: 'Africa/Johannesburg',
    offset: 'UTC+02:00',
    dst: '无',
    city: '约翰内斯堡',
  ),
  TzDatabaseEntry(
    sort: 13,
    zoneId: 'Asia/Kathmandu',
    offset: 'UTC+05:45',
    dst: '无',
    city: '加德满都',
  ),
];
