import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/shared/timezone_catalog_controller.dart';
import 'package:ruoqi_platform_pc/system/shared/table_card.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'tz_channel_selector_dialog.dart';
import 'tz_database_models.dart';
import 'tz_database_toast.dart';
import 'tz_sync_confirm_dialog.dart';

/// 基础-时区数据库 业务正文（对应 时区数据库 原型）。
class TzDatabaseBody extends StatefulWidget {
  const TzDatabaseBody({super.key, this.controller});

  final TimeZoneCatalogController? controller;

  @override
  State<TzDatabaseBody> createState() => _TzDatabaseBodyState();
}

class _TzDatabaseBodyState extends State<TzDatabaseBody> {
  static const _pageSize = 20;

  String _query = '';
  int _page = 0;

  TimeZoneCatalogController get _controller =>
      widget.controller ?? TimeZoneCatalogController.instance;

  List<TzDatabaseEntry> _filteredEntries(List<TzDatabaseEntry> entries) {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty) return entries;
    return entries
        .where(
          (entry) =>
              entry.zoneId.toLowerCase().contains(normalized) ||
              entry.city.toLowerCase().contains(normalized) ||
              entry.offset.toLowerCase().contains(normalized),
        )
        .toList(growable: false);
  }

  Future<void> _sync() async {
    if (_controller.syncing) return;
    final confirmed = await showTzDatabaseSyncConfirm(
      context,
      sourceName: _controller.source.name,
    );
    if (confirmed != true || !mounted) return;

    try {
      final result = await _controller.syncCurrentChannel();
      if (!mounted) return;
      final sourceName = _controller.source.name;
      setState(() => _page = 0);
      showTzDatabaseToast(
        context,
        result.updated
            ? '时区数据库已更新到 ${result.version}，共 ${result.total} 个时区'
            : '已检查 $sourceName，当前已是最新版本（${result.version}）',
      );
    } catch (error) {
      if (!mounted) return;
      showTzDatabaseToast(context, '同步失败：$error');
    }
  }

  Future<void> _selectChannel() async {
    final sourceCode = await showTzDatabaseChannelSelector(
      context,
      sources: _controller.sources,
      selectedCode: _controller.source.code,
    );
    if (!mounted ||
        sourceCode == null ||
        sourceCode == _controller.source.code) {
      return;
    }
    _controller.selectChannel(sourceCode);
    setState(() => _page = 0);
    showTzDatabaseToast(context, '已切换时区数据库渠道为 ${_controller.source.name}');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<RuQiThemeExtension>();
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final source = _controller.source;
        final filtered = _filteredEntries(_controller.entries);
        final totalPages = filtered.isEmpty
            ? 1
            : (filtered.length + _pageSize - 1) ~/ _pageSize;
        final safePage = _page.clamp(0, totalPages - 1);
        final start = safePage * _pageSize;
        final pageEntries = filtered
            .skip(start)
            .take(_pageSize)
            .toList(growable: false);

        return ListView(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          children: [
            UserPageHeader(
              title: '时区数据库',
              description: '按当前启用的时区渠道维护各时区偏移与夏令时规则。',
              actionLabel: '同步',
              actionBusy: _controller.syncing,
              onAction: _sync,
            ),
            const SizedBox(height: RuQiSpacing.md),
            Row(
              children: [
                Text(
                  '当前·时区渠道',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Icon(
                  Icons.hub_outlined,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  source.name,
                  key: const ValueKey('timezone-database-channel-value'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  '(${source.code})',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                OutlinedButton(
                  key: const ValueKey('timezone-database-channel-view'),
                  onPressed: _selectChannel,
                  child: const Text('更换'),
                ),
              ],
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '时区数据库（通常称为 tz 或 zoneinfo）包含代表全球许多代表性'
                          '地点的本地时间历史的代码和数据。它会定期更新以反映政治机构对'
                          '时区边界、UTC 偏移量和夏令时规则所做的更改。'
                          '当前实际使用的数据源见下方渠道信息。',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: RuQiSpacing.xs),
                        Wrap(
                          spacing: RuQiSpacing.lg,
                          runSpacing: RuQiSpacing.xs,
                          children: [
                            _SourceMeta(
                              label: '当前版本',
                              value: source.currentVersion,
                            ),
                            _SourceMeta(
                              label: '时区数量',
                              value: '${source.timezoneCount}',
                            ),
                            _SourceMeta(
                              label: '最近同步',
                              value: source.lastSyncedAt.isEmpty
                                  ? '尚未同步'
                                  : source.lastSyncedAt,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            Row(
              children: [
                Expanded(
                  child: RuQiSearchField(
                    hintText: '搜索时区 ID、城市或 UTC 偏移',
                    onChanged: (value) {
                      setState(() {
                        _query = value;
                        _page = 0;
                      });
                    },
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                Text(
                  '${filtered.length} / ${_controller.entries.length} 个时区',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.md),
            TableCard(
              columns: const [
                (label: 'ID', flex: 6),
                (label: '时区ID', flex: 18),
                (label: 'UTC 偏移量', flex: 11),
                (label: '夏令时', flex: 22),
                (label: '示例城市', flex: 14),
              ],
              rowCount: pageEntries.length,
              emptyText: '没有匹配的时区',
              rowBuilder: (context, index) {
                final entry = pageEntries[index];
                return [
                  CellText('${entry.sort}', strong: true),
                  CellText(entry.zoneId),
                  CellText(entry.offset, muted: true),
                  CellText(entry.dst, muted: true),
                  CellText(entry.city, muted: true),
                ];
              },
            ),
            if (filtered.length > _pageSize) ...[
              const SizedBox(height: RuQiSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '第 ${safePage + 1} / $totalPages 页',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  IconButton(
                    tooltip: '上一页',
                    onPressed: safePage > 0
                        ? () => setState(() => _page = safePage - 1)
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                  ),
                  IconButton(
                    tooltip: '下一页',
                    onPressed: safePage < totalPages - 1
                        ? () => setState(() => _page = safePage + 1)
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SourceMeta extends StatelessWidget {
  const _SourceMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
        children: [
          TextSpan(text: '$label：'),
          TextSpan(
            text: value,
            style: TextStyle(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
