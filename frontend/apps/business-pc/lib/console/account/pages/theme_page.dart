import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../appearance.dart';
import '../../account_widgets.dart';

/// 控制台：背景模式与强调色设置。
class ThemePage extends StatelessWidget {
  const ThemePage({
    super.key,
    required this.themeMode,
    required this.accent,
    this.onThemeModeChanged,
    this.onAccentChanged,
  });

  final ThemeMode themeMode;
  final Color accent;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final ValueChanged<Color>? onAccentChanged;

  @override
  Widget build(BuildContext context) {
    final background = backgroundChoices.firstWhere(
      (choice) => choice.mode == themeMode,
      orElse: () => backgroundChoices.first,
    );
    final accentChoice = accentChoices.firstWhere(
      (choice) => choice.color == accent,
      orElse: () => AccentChoice('自定义', accent),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '主题',
            description: '调整控制台的背景模式与界面强调色，选择后会立即应用到整个平台。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AccountSectionTitle(
                        title: '背景模式',
                        description: '当前：${background.label}',
                      ),
                      const SizedBox(height: RuQiSpacing.lg),
                      Wrap(
                        spacing: RuQiSpacing.sm,
                        runSpacing: RuQiSpacing.sm,
                        children: [
                          for (final choice in backgroundChoices)
                            _BackgroundOption(
                              key: ValueKey('theme-mode-${choice.mode.name}'),
                              choice: choice,
                              selected: choice.mode == themeMode,
                              onTap: onThemeModeChanged == null
                                  ? null
                                  : () => onThemeModeChanged!(choice.mode),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                AccountPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AccountSectionTitle(
                        title: '强调色',
                        description: '当前：${accentChoice.label}',
                      ),
                      const SizedBox(height: RuQiSpacing.lg),
                      Wrap(
                        spacing: RuQiSpacing.sm,
                        runSpacing: RuQiSpacing.sm,
                        children: [
                          for (final choice in accentChoices)
                            _AccentOption(
                              key: ValueKey('theme-accent-${choice.label}'),
                              choice: choice,
                              selected: choice.color == accent,
                              onTap: onAccentChanged == null
                                  ? null
                                  : () => onAccentChanged!(choice.color),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundOption extends StatelessWidget {
  const _BackgroundOption({
    super.key,
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final BackgroundChoice choice;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foreground = selected
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return SizedBox(
      width: 132,
      child: Material(
        color: selected
            ? colorScheme.primaryContainer
            : colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: selected ? colorScheme.primary : colorScheme.outlineVariant,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: RuQiSpacing.sm,
              vertical: 11,
            ),
            child: Row(
              children: [
                Icon(choice.icon, size: 18, color: foreground),
                const SizedBox(width: RuQiSpacing.xs),
                Expanded(
                  child: Text(
                    choice.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: foreground,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (selected)
                  Icon(Icons.check_rounded, size: 16, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AccentOption extends StatelessWidget {
  const _AccentOption({
    super.key,
    required this.choice,
    required this.selected,
    required this.onTap,
  });

  final AccentChoice choice;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Tooltip(
      message: choice.label,
      child: Material(
        color: selected
            ? colorScheme.surfaceContainerHigh
            : colorScheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(
            color: selected ? choice.color : colorScheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 88,
            height: 40,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: choice.color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  choice.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                if (selected) ...[
                  const SizedBox(width: 2),
                  Icon(Icons.check_rounded, size: 14, color: choice.color),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
