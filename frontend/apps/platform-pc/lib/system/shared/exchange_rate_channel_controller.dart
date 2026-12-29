import 'package:flutter/foundation.dart';

import '../basic_module/rate_history_page/exchange_rate_channel_models.dart';

/// 单次汇率渠道在线更新结果。
class ExchangeRateChannelSyncResult {
  const ExchangeRateChannelSyncResult({
    required this.sourceCode,
    required this.version,
    required this.rateCount,
    required this.updated,
  });

  final String sourceCode;
  final String version;
  final int rateCount;
  final bool updated;
}

/// 汇率页与汇率渠道页共用的渠道状态。
class ExchangeRateChannelController extends ChangeNotifier {
  ExchangeRateChannelController({
    List<ExchangeRateChannelInfo>? sources,
    String? activeSourceCode,
    this.onSync,
  }) {
    final initialSources = sources ?? defaultExchangeRateChannels;
    if (initialSources.isEmpty) {
      throw ArgumentError.value(sources, 'sources', '至少需要一个汇率渠道');
    }
    _sources = List.of(initialSources);
    _activeSourceCode = activeSourceCode ?? _sources.first.code;
    if (!_sources.any((item) => item.code == _activeSourceCode)) {
      _activeSourceCode = _sources.first.code;
    }
    _syncActiveFlags();
  }

  static final ExchangeRateChannelController instance =
      ExchangeRateChannelController();

  final Future<ExchangeRateChannelInfo> Function(String sourceCode)? onSync;

  late List<ExchangeRateChannelInfo> _sources;
  late String _activeSourceCode;
  String? _syncingSourceCode;

  List<ExchangeRateChannelInfo> get sources => List.unmodifiable(_sources);
  ExchangeRateChannelInfo get source => _sources.firstWhere(
    (item) => item.code == _activeSourceCode,
    orElse: () => _sources.first,
  );
  String get activeSourceCode => _activeSourceCode;
  bool get syncing => _syncingSourceCode != null;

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

  Future<ExchangeRateChannelSyncResult> syncChannel(String sourceCode) async {
    final index = _sources.indexWhere((item) => item.code == sourceCode);
    if (index < 0) {
      throw ArgumentError.value(sourceCode, 'sourceCode', '汇率渠道不存在');
    }
    if (_syncingSourceCode != null) {
      final current = _sources[index];
      return ExchangeRateChannelSyncResult(
        sourceCode: sourceCode,
        version: current.currentVersion,
        rateCount: current.rateCount,
        updated: false,
      );
    }

    final current = _sources[index];
    _syncingSourceCode = sourceCode;
    notifyListeners();
    try {
      ExchangeRateChannelInfo updated;
      if (onSync != null) {
        updated = await onSync!(sourceCode);
      } else {
        await Future<void>.delayed(const Duration(milliseconds: 280));
        updated = current.copyWith(
          currentVersion: '2026.12.28',
          latestVersion: '2026.12.28',
          status: 1,
          lastSyncedAt: _formatNow(),
          lastCheckedAt: _formatNow(),
          lastError: '',
        );
      }
      _sources[index] = updated.copyWith(
        isActive: sourceCode == _activeSourceCode,
      );
      return ExchangeRateChannelSyncResult(
        sourceCode: sourceCode,
        version: updated.currentVersion,
        rateCount: updated.rateCount,
        updated: current.currentVersion != updated.currentVersion,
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

  void resetPrototypeCatalog() {
    _sources = List.of(defaultExchangeRateChannels);
    _activeSourceCode = _sources.first.code;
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
