import 'package:material_ui/material_ui.dart';

import 'theme/tokens.dart';

/// 通用分段标签（胶囊切换）。
///
/// [items] 由「值 + 文案」组成；选中项使用 `surfaceContainerHighest` 底色，
/// 未选中项透明，整组使用 `surfaceContainerLow` 容器与 1px 描边。
class RuQiSegmentedTabs<T> extends StatelessWidget {
  const RuQiSegmentedTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.itemKey,
  });

  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onChanged;

  /// 为每个标签生成稳定的测试 / 交互 Key。
  final Key? Function(T value)? itemKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < items.length; index++) ...[
            _SegmentedTab(
              key: itemKey?.call(items[index].$1),
              label: items[index].$2,
              selected: items[index].$1 == selected,
              onTap: () => onChanged(items[index].$1),
            ),
            if (index != items.length - 1) const SizedBox(width: 2),
          ],
        ],
      ),
    );
  }
}

class _SegmentedTab extends StatelessWidget {
  const _SegmentedTab({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        child: AnimatedContainer(
          duration: RuQiMotion.resolve(context, RuQiMotion.fast),
          curve: RuQiMotion.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.surfaceContainerHighest
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.outlineVariant
                  : Colors.transparent,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
