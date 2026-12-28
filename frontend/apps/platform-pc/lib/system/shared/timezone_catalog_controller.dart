import 'package:flutter/foundation.dart';

import '../basic_module/tz_database_page/tz_database_models.dart';

/// 单次在线同步的结果。
class TimeZoneSyncResult {
  const TimeZoneSyncResult({
    required this.version,
    required this.total,
    required this.updated,
  });

  final String version;
  final int total;
  final bool updated;
}

/// 后端返回的一份完整时区目录。
class TimeZoneCatalogSnapshot {
  const TimeZoneCatalogSnapshot({required this.source, required this.entries});

  final TzDataSourceInfo source;
  final List<TzDatabaseEntry> entries;
}

/// 时区数据库与时区渠道共用的目录状态。
///
/// 原型模式使用 IANA 2026f 快照模拟在线获取；接入后端后，可将
/// [onSync] 替换为 `/platform/system/base/timezone/sync` 请求，页面无需修改。
class TimeZoneCatalogController extends ChangeNotifier {
  TimeZoneCatalogController({
    List<TzDatabaseEntry>? entries,
    TzDataSourceInfo? source,
    this.onSync,
  }) : _entries = List.unmodifiable(entries ?? tzDatabaseEntries),
       _source = source ?? defaultTzDataSource;

  static final TimeZoneCatalogController instance = TimeZoneCatalogController();

  final Future<TimeZoneCatalogSnapshot> Function()? onSync;

  List<TzDatabaseEntry> _entries;
  TzDataSourceInfo _source;
  bool _syncing = false;

  List<TzDatabaseEntry> get entries => _entries;
  TzDataSourceInfo get source => _source;
  bool get syncing => _syncing;

  Future<TimeZoneSyncResult> syncFromIana() async {
    if (_syncing) {
      return TimeZoneSyncResult(
        version: _source.currentVersion,
        total: _entries.length,
        updated: false,
      );
    }

    _syncing = true;
    notifyListeners();
    try {
      if (onSync != null) {
        final previousVersion = _source.currentVersion;
        final snapshot = await onSync!();
        _source = snapshot.source;
        _entries = List.unmodifiable(snapshot.entries);
        return TimeZoneSyncResult(
          version: snapshot.source.currentVersion,
          total: snapshot.entries.length,
          updated: previousVersion != snapshot.source.currentVersion,
        );
      }

      await Future<void>.delayed(const Duration(milliseconds: 280));
      const updatedVersion = '2026f';
      final wasCurrent = _source.currentVersion == updatedVersion;
      final fetchedAt = _formatNow();
      _source = _source.copyWith(
        currentVersion: updatedVersion,
        latestVersion: updatedVersion,
        timezoneCount: _entries.length,
        status: 1,
        lastSyncedAt: fetchedAt,
        lastCheckedAt: fetchedAt,
        lastError: '',
      );
      return TimeZoneSyncResult(
        version: updatedVersion,
        total: _entries.length,
        updated: !wasCurrent,
      );
    } catch (error) {
      _source = _source.copyWith(
        status: 0,
        lastCheckedAt: _formatNow(),
        lastError: '$error',
      );
      rethrow;
    } finally {
      _syncing = false;
      notifyListeners();
    }
  }

  /// 供测试和真实 API 接入后替换目录数据。
  void replaceCatalog({
    required TzDataSourceInfo source,
    required List<TzDatabaseEntry> entries,
  }) {
    _source = source;
    _entries = List.unmodifiable(entries);
    notifyListeners();
  }

  static String _formatNow() {
    final now = DateTime.now();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)} '
        '${twoDigits(now.hour)}:${twoDigits(now.minute)}:'
        '${twoDigits(now.second)}';
  }
}
