import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

/// 通用渠道选择项。
class RuoQiChannelSelectorOption {
  const RuoQiChannelSelectorOption({
    required this.code,
    required this.name,
    required this.subtitle,
    required this.active,
  });

  final String code;
  final String name;
  final String subtitle;
  final bool active;
}

/// 通用渠道选择弹窗。
Future<String?> showRuoQiChannelSelectorDialog(
  BuildContext context, {
  required String title,
  required String description,
  required String keyPrefix,
  required List<RuoQiChannelSelectorOption> options,
  required String selectedCode,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _RuoQiChannelSelectorDialog(
      title: title,
      description: description,
      keyPrefix: keyPrefix,
      options: options,
      selectedCode: selectedCode,
    ),
  );
}

class _RuoQiChannelSelectorDialog extends StatefulWidget {
  const _RuoQiChannelSelectorDialog({
    required this.title,
    required this.description,
    required this.keyPrefix,
    required this.options,
    required this.selectedCode,
  });

  final String title;
  final String description;
  final String keyPrefix;
  final List<RuoQiChannelSelectorOption> options;
  final String selectedCode;

  @override
  State<_RuoQiChannelSelectorDialog> createState() =>
      _RuoQiChannelSelectorDialogState();
}

class _RuoQiChannelSelectorDialogState
    extends State<_RuoQiChannelSelectorDialog> {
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
      key: ValueKey('${widget.keyPrefix}-dialog'),
      title: Row(
        children: [
          Icon(Icons.hub_outlined, size: 21, color: scheme.primary),
          const SizedBox(width: RuQiSpacing.sm),
          Text(widget.title),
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
                  widget.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                for (final (index, option) in widget.options.indexed) ...[
                  _ChannelOption(
                    keyPrefix: widget.keyPrefix,
                    option: option,
                    selected: option.code == _selectedCode,
                    onTap: () => setState(() => _selectedCode = option.code),
                  ),
                  if (index < widget.options.length - 1)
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
          key: ValueKey('${widget.keyPrefix}-apply'),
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
    required this.keyPrefix,
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final String keyPrefix;
  final RuoQiChannelSelectorOption option;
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
        key: ValueKey('$keyPrefix-option-${option.code}'),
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
                      option.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      option.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (option.active) ...[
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
