import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_database_models.dart';
import 'package:ruoqi_platform_pc/system/shared/timezone_catalog_controller.dart';

void main() {
  test('在线同步回调会替换元数据和完整时区目录', () async {
    const syncedSource = TzDataSourceInfo(
      code: 'iana_tzdb',
      name: 'IANA Time Zone Database',
      homepage: 'https://www.iana.org/time-zones',
      dataUrl: 'https://data.iana.org/time-zones/tzdata-latest.tar.gz',
      currentVersion: '2026f',
      latestVersion: '2026f',
      timezoneCount: 313,
      status: 1,
      lastSyncedAt: '2026-12-28 17:00:00',
      lastCheckedAt: '2026-12-28 17:00:00',
      lastError: '',
    );
    const reportedEntries = [
      TzDatabaseEntry(
        sort: 1,
        zoneId: 'Asia/Shanghai',
        offset: 'UTC+08:00',
        dst: '无',
        city: 'Shanghai',
      ),
    ];

    final controller = TimeZoneCatalogController(
      entries: tzDatabaseEntries,
      source: defaultTzDataSource,
      onSync: () async => const TimeZoneCatalogSnapshot(
        source: syncedSource,
        entries: reportedEntries,
      ),
    );

    final result = await controller.syncFromIana();

    expect(result.updated, isTrue);
    expect(result.version, '2026f');
    expect(result.total, 1);
    expect(controller.source.currentVersion, '2026f');
    expect(controller.source.timezoneCount, 313);
    expect(controller.entries, reportedEntries);
    expect(controller.syncing, isFalse);
  });
}
