import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_database_toast.dart';
import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_database_models.dart';
import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_sync_confirm_dialog.dart';
import 'package:ruoqi_platform_pc/system/shared/timezone_catalog_controller.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

/// 渠道-时区渠道。
///
/// 时区渠道属于基础数据同步渠道，不属于短信、邮件、OTT 等业务发送平台。
/// 页面管理全部时区渠道及在线更新状态，使用哪个渠道由时区数据库页面选择。
class TimezoneChannelBody extends StatelessWidget {
  const TimezoneChannelBody({super.key, this.controller});

  final TimeZoneCatalogController? controller;

  TimeZoneCatalogController get _controller =>
      controller ?? TimeZoneCatalogController.instance;

  TzDataSourceInfo? _sourceByCode(String sourceCode) {
    for (final source in _controller.sources) {
      if (source.code == sourceCode) return source;
    }
    return null;
  }

  Future<void> _sync(BuildContext context, String sourceCode) async {
    if (_controller.syncing) return;
    final channel = _sourceByCode(sourceCode);
    if (channel == null) return;

    final confirmed = await showTzDatabaseSyncConfirm(
      context,
      sourceName: channel.name,
    );
    if (confirmed != true || !context.mounted) return;

    try {
      final result = await _controller.syncChannel(sourceCode);
      if (!context.mounted) return;
      final sourceName = _sourceByCode(sourceCode)?.name ?? sourceCode;
      showTzDatabaseToast(
        context,
        result.updated
            ? '已从 $sourceName 获取 ${result.version}，更新 ${result.total} 个时区'
            : '已检查 $sourceName，当前已是最新版本（${result.version}）',
      );
    } catch (error) {
      if (!context.mounted) return;
      showTzDatabaseToast(context, '在线获取更新失败：$error');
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
            UserPageHeader(title: '时区渠道', description: '管理时区数据源渠道及在线更新状态。'),
            const SizedBox(height: RuQiSpacing.md),
            Container(
              padding: const EdgeInsets.all(RuQiSpacing.md),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant,
                  width: 1,
                ),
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
                      '这里维护所有可用的时区数据源渠道。'
                      '具体使用哪个渠道，请在“基础 → 时区数据库”页面选择。',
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
                  '时区渠道列表',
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
              _ChannelCard(
                source: source,
                syncing: _controller.isSourceSyncing(source.code),
                anySyncing: _controller.syncing,
                onSync: () => _sync(context, source.code),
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

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.source,
    required this.syncing,
    required this.anySyncing,
    required this.onSync,
  });

  final TzDataSourceInfo source;
  final bool syncing;
  final bool anySyncing;
  final VoidCallback onSync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: ValueKey('timezone-channel-card-${source.code}'),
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
                    Icons.hub_outlined,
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
                _ChannelStatusPill(
                  syncing: syncing,
                  status: source.status,
                  hasUpdate: source.hasUpdate,
                  checked: source.lastCheckedAt.isNotEmpty,
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.lg),
            _SourceUrlRow(
              icon: Icons.language_rounded,
              label: '数据源主页',
              value: source.homepage,
            ),
            const SizedBox(height: RuQiSpacing.sm),
            _SourceUrlRow(
              icon: Icons.cloud_download_outlined,
              label: '在线更新地址',
              value: source.dataUrl,
            ),
            const SizedBox(height: RuQiSpacing.lg),
            Divider(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: RuQiSpacing.lg),
            Wrap(
              spacing: RuQiSpacing.md,
              runSpacing: RuQiSpacing.md,
              children: [
                _SourceMetric(label: '当前版本', value: source.currentVersion),
                _SourceMetric(
                  label: '最近检查',
                  value: source.lastCheckedAt.isEmpty
                      ? '尚未检查'
                      : source.lastCheckedAt,
                ),
                _SourceMetric(label: '时区数量', value: '${source.timezoneCount}'),
                _SourceMetric(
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
                  '最近一次同步失败：${source.lastError}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: RuQiSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    source.hasUpdate
                        ? '检测到可用版本 ${source.latestVersion}，可在线更新该渠道。'
                        : '在线获取会下载最新数据并更新该渠道的时区快照。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                FilledButton.icon(
                  key: ValueKey('timezone-channel-sync-${source.code}'),
                  onPressed: anySyncing ? null : onSync,
                  style: RuQiButtonStyles.primary(context),
                  icon: syncing
                      ? const SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.sync_rounded, size: 17),
                  label: Text(syncing ? '同步中...' : '在线获取更新'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelStatusPill extends StatelessWidget {
  const _ChannelStatusPill({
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
        '同步中',
        theme.colorScheme.primaryContainer,
        theme.colorScheme.primary,
      ),
      (_, 0, _, _) => (
        '同步异常',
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

class _SourceUrlRow extends StatelessWidget {
  const _SourceUrlRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 17, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: RuQiSpacing.sm),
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

class _SourceMetric extends StatelessWidget {
  const _SourceMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 220,
      padding: const EdgeInsets.all(RuQiSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
