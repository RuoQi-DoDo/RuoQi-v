import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_database_toast.dart';
import 'package:ruoqi_platform_pc/system/basic_module/tz_database_page/tz_sync_confirm_dialog.dart';
import 'package:ruoqi_platform_pc/system/shared/timezone_catalog_controller.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

/// 渠道-时区渠道。
///
/// IANA tzdb 是基础数据同步渠道，不属于短信、邮件、OTT 等业务发送平台。
/// 这里展示数据源状态，并提供在线获取最新 tzdata 的入口。
class TimezoneChannelBody extends StatelessWidget {
  const TimezoneChannelBody({
    super.key,
    this.controller,
    this.onOpenTimezoneDatabase,
  });

  final TimeZoneCatalogController? controller;
  final VoidCallback? onOpenTimezoneDatabase;

  TimeZoneCatalogController get _controller =>
      controller ?? TimeZoneCatalogController.instance;

  Future<void> _sync(BuildContext context) async {
    if (_controller.syncing) return;
    final confirmed = await showTzDatabaseSyncConfirm(context);
    if (confirmed != true || !context.mounted) return;

    try {
      final result = await _controller.syncFromIana();
      if (!context.mounted) return;
      showTzDatabaseToast(
        context,
        result.updated
            ? '已从 IANA 获取 ${result.version}，更新 ${result.total} 个时区'
            : '已检查 IANA 数据，当前已是最新版本（${result.version}）',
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
        final source = _controller.source;
        final theme = Theme.of(context);
        final ext = theme.extension<RuQiThemeExtension>();

        return ListView(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          children: [
            UserPageHeader(
              title: '时区渠道',
              description: '连接 IANA 官方时区数据库，在线获取并更新全球时区与夏令时规则。',
              actionLabel: '在线获取更新',
              actionBusy: _controller.syncing,
              onAction: () => _sync(context),
            ),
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
                      '时区渠道负责同步 IANA Time Zone Database（tzdb）。'
                      '服务端从 ${source.dataUrl} 获取最新数据，校验版本并编译后，'
                      '以原子方式替换当前时区数据库。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            Card(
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
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.public_rounded,
                            size: 25,
                            color: theme.colorScheme.primary,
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
                                  color: theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '官方 tzdata 数据源 · 全球代表性时区与夏令时规则',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: RuQiSpacing.md),
                        _ChannelStatusPill(
                          syncing: _controller.syncing,
                          status: source.status,
                          hasUpdate: source.hasUpdate,
                          checked: source.lastCheckedAt.isNotEmpty,
                        ),
                      ],
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    _SourceUrlRow(
                      icon: Icons.language_rounded,
                      label: '官方主页',
                      value: source.homepage,
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    _SourceUrlRow(
                      icon: Icons.cloud_download_outlined,
                      label: '在线更新地址',
                      value: source.dataUrl,
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    Divider(height: 1, color: theme.colorScheme.outlineVariant),
                    const SizedBox(height: RuQiSpacing.lg),
                    Wrap(
                      spacing: RuQiSpacing.md,
                      runSpacing: RuQiSpacing.md,
                      children: [
                        _SourceMetric(
                          label: '当前版本',
                          value: source.currentVersion,
                        ),
                        _SourceMetric(
                          label: '最近检查',
                          value: source.lastCheckedAt.isEmpty
                              ? '尚未检查'
                              : source.lastCheckedAt,
                        ),
                        _SourceMetric(
                          label: '时区数量',
                          value: '${source.timezoneCount}',
                        ),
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
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '最近一次同步失败：${source.lastError}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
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
                                ? '检测到可用版本 ${source.latestVersion}，可在线更新。'
                                : '在线获取会下载最新 tzdata、校验版本并更新所有时区偏移。',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(width: RuQiSpacing.md),
                        if (onOpenTimezoneDatabase != null)
                          OutlinedButton(
                            onPressed: onOpenTimezoneDatabase,
                            child: const Text('查看时区数据库'),
                          ),
                        const SizedBox(width: RuQiSpacing.sm),
                        FilledButton.icon(
                          onPressed: _controller.syncing
                              ? null
                              : () => _sync(context),
                          style: RuQiButtonStyles.primary(context),
                          icon: _controller.syncing
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync_rounded, size: 17),
                          label: Text(
                            _controller.syncing ? '同步中...' : '在线获取更新',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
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
        '可更新',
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
