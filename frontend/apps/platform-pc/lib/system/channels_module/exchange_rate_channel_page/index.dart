import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/basic_module/rate_history_page/exchange_rate_channel_models.dart';
import 'package:ruoqi_platform_pc/system/basic_module/rate_history_page/rate_history_toast.dart';
import 'package:ruoqi_platform_pc/system/shared/channel_metrics_bar.dart';
import 'package:ruoqi_platform_pc/system/shared/exchange_rate_channel_controller.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

/// 渠道-汇率渠道。
///
/// 管理全部汇率数据源渠道及在线更新状态；具体使用哪个渠道由“基础 → 汇率”选择。
class ExchangeRateChannelBody extends StatelessWidget {
  const ExchangeRateChannelBody({super.key, this.controller});

  final ExchangeRateChannelController? controller;

  ExchangeRateChannelController get _controller =>
      controller ?? ExchangeRateChannelController.instance;

  Future<void> _sync(
    BuildContext context,
    ExchangeRateChannelInfo source,
  ) async {
    if (_controller.syncing) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('更新汇率渠道'),
        content: Text('将从 ${source.name} 在线获取最新汇率数据，确定继续吗？'),
        actions: [
          TextButton(
            style: RuQiButtonStyles.tertiary(context),
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            style: RuQiButtonStyles.primary(context),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('更新'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final result = await _controller.syncChannel(source.code);
      if (!context.mounted) return;
      showRateHistoryToast(
        context,
        result.updated
            ? '已从 ${source.name} 更新 ${result.rateCount} 条汇率数据'
            : '已检查 ${source.name}，当前已是最新版本（${result.version}）',
      );
    } catch (error) {
      if (!context.mounted) return;
      showRateHistoryToast(context, '在线更新失败：$error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final sources = _controller.sources;
        final theme = Theme.of(context);
        final ext = theme.extension<RuQiThemeExtension>();
        return ListView(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          children: [
            const UserPageHeader(
              title: '汇率渠道',
              description: '管理汇率数据源渠道及在线更新状态。',
            ),
            const SizedBox(height: RuQiSpacing.md),
            Container(
              padding: const EdgeInsets.all(RuQiSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: ext?.info ?? theme.colorScheme.primary,
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  Expanded(
                    child: Text(
                      '这里维护所有可用的汇率数据源渠道。'
                      '具体使用哪个渠道，请在“基础 → 汇率”页面选择。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: RuQiSpacing.lg),
            Row(
              children: [
                Text(
                  '汇率渠道列表',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Text(
                  '共 ${sources.length} 个',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.md),
            for (final (index, source) in sources.indexed) ...[
              _ExchangeRateChannelCard(
                source: source,
                syncing: _controller.isSourceSyncing(source.code),
                anySyncing: _controller.syncing,
                onSync: () => _sync(context, source),
              ),
              if (index < sources.length - 1)
                const SizedBox(height: RuQiSpacing.md),
            ],
          ],
        );
      },
    );
  }
}

class _ExchangeRateChannelCard extends StatelessWidget {
  const _ExchangeRateChannelCard({
    required this.source,
    required this.syncing,
    required this.anySyncing,
    required this.onSync,
  });

  final ExchangeRateChannelInfo source;
  final bool syncing;
  final bool anySyncing;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: ValueKey('exchange-rate-channel-card-${source.code}'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.currency_exchange_rounded,
                    size: 25,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        source.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '渠道编码 ${source.code} · 适配器 ${source.provider}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                _RateChannelStatusPill(
                  syncing: syncing,
                  status: source.status,
                  hasUpdate: source.hasUpdate,
                  checked: source.lastCheckedAt.isNotEmpty,
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.lg),
            _InfoRow(label: '数据源主页', value: source.homepage),
            const SizedBox(height: RuQiSpacing.sm),
            _InfoRow(label: '在线更新地址', value: source.dataUrl),
            const SizedBox(height: RuQiSpacing.md),
            RuoQiChannelMetricsBar(
              metrics: [
                RuoQiChannelMetric(label: '当前版本', value: source.currentVersion),
                RuoQiChannelMetric(
                  label: '最近检查',
                  value: source.lastCheckedAt.isEmpty
                      ? '尚未检查'
                      : source.lastCheckedAt,
                ),
                RuoQiChannelMetric(label: '汇率数量', value: '${source.rateCount}'),
                RuoQiChannelMetric(
                  label: '最近同步',
                  value: source.lastSyncedAt.isEmpty
                      ? '尚未同步'
                      : source.lastSyncedAt,
                ),
              ],
            ),
            if (source.status == 0 && source.lastError.isNotEmpty) ...[
              const SizedBox(height: RuQiSpacing.md),
              Container(
                padding: const EdgeInsets.all(RuQiSpacing.sm),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '最近一次更新失败：${source.lastError}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: RuQiSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    source.hasUpdate
                        ? '检测到可用版本 ${source.latestVersion}，可在线更新该渠道。'
                        : '在线获取会下载最新汇率数据并更新该渠道的数据快照。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                FilledButton.icon(
                  key: ValueKey('exchange-rate-channel-sync-${source.code}'),
                  onPressed: anySyncing ? null : onSync,
                  style: RuQiButtonStyles.primary(context),
                  icon: syncing
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded, size: 17),
                  label: Text(syncing ? '更新中...' : '在线获取更新'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RateChannelStatusPill extends StatelessWidget {
  const _RateChannelStatusPill({
    required this.syncing,
    required this.status,
    required this.hasUpdate,
    required this.checked,
  });

  final bool syncing;
  final int status;
  final bool hasUpdate;
  final bool checked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (label, background, foreground) = switch ((
      syncing,
      status,
      hasUpdate,
      checked,
    )) {
      (true, _, _, _) => (
        '更新中',
        theme.colorScheme.primaryContainer,
        theme.colorScheme.primary,
      ),
      (_, 0, _, _) => (
        '更新异常',
        theme.colorScheme.errorContainer,
        theme.colorScheme.onErrorContainer,
      ),
      (_, _, true, _) => (
        '发现更新',
        theme.colorScheme.primaryContainer,
        theme.colorScheme.primary,
      ),
      (_, _, _, true) => (
        '已是最新',
        theme.colorScheme.surfaceContainerHigh,
        theme.colorScheme.onSurfaceVariant,
      ),
      _ => (
        '待检查',
        theme.colorScheme.surfaceContainerHigh,
        theme.colorScheme.onSurfaceVariant,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
