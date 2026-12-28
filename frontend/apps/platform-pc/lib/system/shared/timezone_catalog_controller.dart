import 'package:flutter/foundation.dart';

import '../basic_module/tz_database_page/tz_database_models.dart';

/// 单次在线同步的结果。
class TimeZoneSyncResult {
  const TimeZoneSyncResult({
    required this.sourceCode,
    required this.version,
    required this.total,
    required this.updated,
  });

  final String sourceCode;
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
/// 原型模式提供多个渠道并支持切换；接入后端后，可将 [onSync] 替换为
/// `/platform/system/base/timezone/sync` 请求，页面无需修改。
class TimeZoneCatalogController extends ChangeNotifier {
  TimeZoneCatalogController({
    List<TzDataSourceInfo>? sources,
    String? activeSourceCode,
    Map<String, List<TzDatabaseEntry>>? entriesBySource,
    List<TzDatabaseEntry>? entries,
    TzDataSourceInfo? source,
    this.onSync,
  }) {
    final initialSources =
        sources ?? (source == null ? defaultTzDataSources : [source]);
    if (initialSources.isEmpty) {
      throw ArgumentError.value(sources, 'sources', '至少需要一个时区渠道');
    }

    _sources = List.of(initialSources);
    _activeSourceCode = activeSourceCode ?? source?.code ?? _sources.first.code;
    if (!_sources.any((item) => item.code == _activeSourceCode)) {
      _activeSourceCode = _sources.first.code;
    }
    _entriesBySource = {
      for (final item in _sources)
        item.code: List.unmodifiable(
          entriesBySource?[item.code] ?? entries ?? tzDatabaseEntries,
        ),
    };
    _syncActiveFlags();
  }

  static final TimeZoneCatalogController instance = TimeZoneCatalogController();

  final Future<TimeZoneCatalogSnapshot> Function(String sourceCode)? onSync;

  late List<TzDataSourceInfo> _sources;
  late String _activeSourceCode;
  late Map<String, List<TzDatabaseEntry>> _entriesBySource;
  String? _syncingSourceCode;

  List<TzDataSourceInfo> get sources => List.unmodifiable(_sources);
  List<TzDatabaseEntry> get entries =>
      _entriesBySource[_activeSourceCode] ?? const [];
  TzDataSourceInfo get source => _sources.firstWhere(
    (item) => item.code == _activeSourceCode,
    orElse: () => _sources.first,
  );
  String get activeSourceCode => _activeSourceCode;
  bool get syncing => _syncingSourceCode != null;

  bool isSourceActive(String sourceCode) => sourceCode == _activeSourceCode;
  bool isSourceSyncing(String sourceCode) => _syncingSourceCode == sourceCode;

  void selectChannel(String sourceCode) {
    if (sourceCode == _activeSourceCode ||
        !_sources.any((item) => item.code == sourceCode)) {
      return;
    }
    _activeSourceCode = sourceCode;
    _syncActiveFlags();
    notifyListeners();
  }

  Future<TimeZoneSyncResult> syncCurrentChannel() {
    return syncChannel(_activeSourceCode);
  }

  Future<TimeZoneSyncResult> syncChannel(String sourceCode) async {
    final index = _sources.indexWhere((item) => item.code == sourceCode);
    if (index < 0) {
      throw ArgumentError.value(sourceCode, 'sourceCode', '时区渠道不存在');
    }
    if (_syncingSourceCode != null) {
      final active = _sources[index];
      return TimeZoneSyncResult(
        sourceCode: sourceCode,
        version: active.currentVersion,
        total: _entriesBySource[sourceCode]?.length ?? 0,
        updated: false,
      );
    }

    final current = _sources[index];
    _syncingSourceCode = sourceCode;
    notifyListeners();
    try {
      if (onSync != null) {
        final snapshot = await onSync!(sourceCode);
        _sources[index] = snapshot.source.copyWith(
          isActive: isSourceActive(sourceCode),
        );
        _entriesBySource[sourceCode] = List.unmodifiable(snapshot.entries);
        return TimeZoneSyncResult(
          sourceCode: sourceCode,
          version: snapshot.source.currentVersion,
          total: snapshot.entries.length,
          updated: current.currentVersion != snapshot.source.currentVersion,
        );
      }

      await Future<void>.delayed(const Duration(milliseconds: 280));
      const updatedVersion = '2026f';
      final wasCurrent = current.currentVersion == updatedVersion;
      final fetchedAt = _formatNow();
      final sourceEntries = _entriesBySource[sourceCode] ?? const [];
      _sources[index] = current.copyWith(
        currentVersion: updatedVersion,
        latestVersion: updatedVersion,
        timezoneCount: sourceEntries.length,
        status: 1,
        lastSyncedAt: fetchedAt,
        lastCheckedAt: fetchedAt,
        lastError: '',
      );
      return TimeZoneSyncResult(
        sourceCode: sourceCode,
        version: updatedVersion,
        total: sourceEntries.length,
        updated: !wasCurrent,
      );
    } catch (error) {
      _sources[index] = current.copyWith(
        status: 0,
        lastCheckedAt: _formatNow(),
        lastError: '$error',
      );
      rethrow;
    } finally {
      _syncingSourceCode = null;
      notifyListeners();
    }
  }

  /// 供测试和真实 API 接入后替换当前渠道目录。
  void replaceCatalog({
    required TzDataSourceInfo source,
    required List<TzDatabaseEntry> entries,
  }) {
    final index = _sources.indexWhere((item) => item.code == source.code);
    if (index >= 0) {
      _sources[index] = source;
    } else {
      _sources.add(source);
    }
    _activeSourceCode = source.code;
    _entriesBySource[source.code] = List.unmodifiable(entries);
    _syncActiveFlags();
    notifyListeners();
  }

  void resetPrototypeCatalog() {
    _sources = List.of(defaultTzDataSources);
    _activeSourceCode = defaultTzDataSource.code;
    _entriesBySource = {
      for (final item in _sources)
        item.code: List.unmodifiable(tzDatabaseEntries),
    };
    _syncActiveFlags();
    notifyListeners();
  }

  void _syncActiveFlags() {
    _sources = [
      for (final item in _sources)
        item.copyWith(isActive: item.code == _activeSourceCode),
    ];
  }

  static String _formatNow() {
    final now = DateTime.now();
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    return '${now.year}-${twoDigits(now.month)}-${twoDigits(now.day)} '
        '${twoDigits(now.hour)}:${twoDigits(now.minute)}:'
        '${twoDigits(now.second)}';
  }
}
