import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'tz_database_models.dart';

/// 查看并选择时区数据库当前使用的渠道。
Future<String?> showTzDatabaseChannelSelector(
  BuildContext context, {
  required List<TzDataSourceInfo> sources,
  required String selectedCode,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _TzDatabaseChannelSelectorDialog(
      sources: sources,
      selectedCode: selectedCode,
    ),
  );
}

class _TzDatabaseChannelSelectorDialog extends StatefulWidget {
  const _TzDatabaseChannelSelectorDialog({
    required this.sources,
    required this.selectedCode,
  });

  final List<TzDataSourceInfo> sources;
  final String selectedCode;

  @override
  State<_TzDatabaseChannelSelectorDialog> createState() =>
      _TzDatabaseChannelSelectorDialogState();
}

class _TzDatabaseChannelSelectorDialogState
    extends State<_TzDatabaseChannelSelectorDialog> {
  late String _selectedCode;

  @override
  void initState() {
    super.initState();
    _selectedCode = widget.selectedCode;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      key: const ValueKey('timezone-database-channel-dialog'),
      title: Row(
        children: [
          Icon(Icons.hub_outlined, size: 21, color: scheme.primary),
          const SizedBox(width: RuQiSpacing.sm),
          const Text('更换时区渠道'),
        ],
      ),
      content: SizedBox(
        width: 520,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 380),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '选择后，时区数据库会立即使用该渠道的数据。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                for (final (index, source) in widget.sources.indexed) ...[
                  _ChannelOption(
                    source: source,
                    selected: source.code == _selectedCode,
                    onTap: () => setState(() => _selectedCode = source.code),
                  ),
                  if (index < widget.sources.length - 1)
                    const SizedBox(height: RuQiSpacing.sm),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          style: RuQiButtonStyles.tertiary(context),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('timezone-database-channel-apply'),
          style: RuQiButtonStyles.primary(context),
          onPressed: _selectedCode == widget.selectedCode
              ? null
              : () => Navigator.of(context).pop(_selectedCode),
          child: const Text('应用'),
        ),
      ],
    );
  }
}

class _ChannelOption extends StatelessWidget {
  const _ChannelOption({
    required this.source,
    required this.selected,
    required this.onTap,
  });

  final TzDataSourceInfo source;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: ValueKey('timezone-database-channel-option-${source.code}'),
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(RuQiSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 21,
                color: selected ? scheme.primary : scheme.outline,
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      source.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${source.code} · 版本 ${source.currentVersion} · ${source.timezoneCount} 个时区',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (source.isActive) ...[
                const SizedBox(width: RuQiSpacing.sm),
                Text(
                  '当前使用',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
