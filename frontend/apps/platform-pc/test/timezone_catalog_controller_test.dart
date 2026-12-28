import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_database_models.dart';
import 'package:ruoqi_platform_pc/system/shared/timezone_catalog_controller.dart';

void main() {
  test('原型目录提供多个时区渠道并支持切换当前渠道', () {
    final controller = TimeZoneCatalogController();

    expect(controller.sources.length, 2);
    expect(controller.source.code, 'iana_tzdb');
    expect(controller.isSourceActive('iana_tzdb'), isTrue);
    expect(controller.isSourceActive('iana_mirror'), isFalse);

    controller.selectChannel('iana_mirror');

    expect(controller.source.code, 'iana_mirror');
    expect(controller.source.name, '企业内网 IANA 镜像');
    expect(controller.isSourceActive('iana_tzdb'), isFalse);
    expect(controller.isSourceActive('iana_mirror'), isTrue);
  });

  test('在线同步按当前渠道编码回调并替换完整目录', () async {
    const mirrorSource = TzDataSourceInfo(
      code: 'iana_mirror',
      provider: 'iana',
      name: 'IANA Mirror',
      homepage: 'https://mirror.example.com/time-zones',
      dataUrl: 'https://mirror.example.com/tzdata-latest.tar.gz',
      currentVersion: '2026d',
      latestVersion: '',
      timezoneCount: 13,
      status: 1,
      lastSyncedAt: '',
      lastCheckedAt: '',
      lastError: '',
    );
    const syncedSource = TzDataSourceInfo(
      code: 'iana_mirror',
      provider: 'iana',
      name: 'IANA Mirror',
      homepage: 'https://mirror.example.com/time-zones',
      dataUrl: 'https://mirror.example.com/tzdata-latest.tar.gz',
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

    String? requestedSourceCode;
    final controller = TimeZoneCatalogController(
      entries: tzDatabaseEntries,
      source: mirrorSource,
      onSync: (sourceCode) async {
        requestedSourceCode = sourceCode;
        return const TimeZoneCatalogSnapshot(
          source: syncedSource,
          entries: reportedEntries,
        );
      },
    );

    final result = await controller.syncCurrentChannel();

    expect(requestedSourceCode, 'iana_mirror');
    expect(result.updated, isTrue);
    expect(result.version, '2026f');
    expect(result.total, 1);
    expect(controller.source.currentVersion, '2026f');
    expect(controller.source.timezoneCount, 313);
    expect(controller.entries, reportedEntries);
    expect(controller.syncing, isFalse);
  });
}
