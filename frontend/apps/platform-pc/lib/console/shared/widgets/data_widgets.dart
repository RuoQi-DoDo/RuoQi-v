// 工作区页面共用的数据展示组件。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../theme/account_theme.dart';

class AccountStatusDot extends StatelessWidget {
  const AccountStatusDot({
    super.key,
    required this.label,
    this.color = accountGreen,
    this.filled = false,
  });

  final String label;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (filled) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: color)),
      ],
    );
  }
}

class AccountMetric extends StatelessWidget {
  const AccountMetric({
    super.key,
    required this.label,
    required this.value,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final String value;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = selected
        ? context.accountPrimary
        : accountMuted(context);
    final content = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(color: foreground),
            ),
            const SizedBox(width: 8),
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: selected
                    ? context.accountPrimary
                    : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
    if (!selected) return content;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.accountPrimary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: content,
    );
  }
}

class AccountAvatar extends StatelessWidget {
  const AccountAvatar({
    super.key,
    required this.label,
    this.color,
    this.size = 30,
    this.logo = false,
  });

  final String label;
  final Color? color;
  final double size;
  final bool logo;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.accountPrimary;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(logo ? 8 : size / 2),
      ),
      child: logo
          ? Icon(Icons.storefront_rounded, color: color, size: size * 0.52)
          : Text(
              label.isEmpty ? '?' : label.characters.first.toUpperCase(),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w700),
            ),
    );
  }
}

class AccountInfoRow extends StatelessWidget {
  const AccountInfoRow({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.trailing,
    this.status,
    this.iconColor,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final Widget? trailing;
  final Widget? status;
  final Color? iconColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final iconColor = this.iconColor ?? context.accountPrimary;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RuQiSpacing.md,
          vertical: RuQiSpacing.md,
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.09),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: RuQiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: RuQiSpacing.xs,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      ?status,
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountMuted(context),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: RuQiSpacing.md),
              trailing!,
            ] else
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: accountMuted(context),
              ),
          ],
        ),
      ),
    );
  }
}

class AccountTableHeader extends StatelessWidget {
  const AccountTableHeader({
    super.key,
    required this.flex,
    required this.labels,
  });

  final List<int> flex;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    assert(flex.length == labels.length);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++)
            Expanded(
              flex: flex[index],
              child: Text(
                labels[index],
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class AccountTableRow extends StatelessWidget {
  const AccountTableRow({
    super.key,
    required this.flex,
    required this.cells,
    this.showDivider = true,
    this.selected = false,
  });

  final List<int> flex;
  final List<Widget> cells;
  final bool showDivider;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    assert(flex.length == cells.length);
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: selected
            ? theme.colorScheme.surfaceContainerLow
            : Colors.transparent,
        border: showDivider
            ? Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              )
            : null,
      ),
      child: Row(
        children: [
          for (var index = 0; index < cells.length; index++)
            Expanded(
              flex: flex[index],
              child: Align(
                alignment: Alignment.centerLeft,
                child: cells[index],
              ),
            ),
        ],
      ),
    );
  }
}

class AccountPagination extends StatelessWidget {
  const AccountPagination({
    super.key,
    required this.total,
    this.pageSize = 10,
    this.selectedCount = 0,
    this.onClearSelection,
    this.onBatchAction,
  });

  final int total;
  final int pageSize;
  final int selectedCount;
  final VoidCallback? onClearSelection;
  final VoidCallback? onBatchAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: RuQiSpacing.xs,
      runSpacing: RuQiSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (selectedCount > 0) ...[
          Text(
            '已选 $selectedCount',
            style: theme.textTheme.bodySmall?.copyWith(
              color: context.accountPrimary,
            ),
          ),
          TextButton(
            onPressed: onClearSelection,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 28),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('清空'),
          ),
          TextButton(
            onPressed: onBatchAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(72, 28),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              foregroundColor: context.accountPrimary,
            ),
            child: const Text('批量操作'),
          ),
          const SizedBox(width: RuQiSpacing.lg),
        ],
        Text(
          '共 $total 条',
          style: theme.textTheme.bodySmall?.copyWith(
            color: accountMuted(context),
          ),
        ),
        DropdownButtonHideUnderline(
          child: DropdownButton<int>(
            value: pageSize,
            isDense: true,
            style: theme.textTheme.bodySmall,
            items: const [
              DropdownMenuItem(value: 10, child: Text('10 条/页')),
              DropdownMenuItem(value: 20, child: Text('20 条/页')),
            ],
            onChanged: (_) {},
          ),
        ),
        for (final page in const ['1', '2', '3'])
          _PageChip(label: page, selected: page == '1'),
        const Text('前往'),
        SizedBox(
          width: 42,
          height: 28,
          child: TextField(
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
            decoration: const InputDecoration(
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ),
        const Text('页'),
      ],
    );
  }
}

class _PageChip extends StatelessWidget {
  const _PageChip({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? context.accountPrimary : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: theme.textTheme.bodySmall?.copyWith(
          color: selected ? theme.colorScheme.onPrimary : accountMuted(context),
        ),
      ),
    );
  }
}
