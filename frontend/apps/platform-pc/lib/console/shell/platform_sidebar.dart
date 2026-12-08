import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

enum PlatformConsoleSection {
  workbench('workbench', label: '工作台', icon: Icons.grid_view_rounded),
  tasks('tasks', label: '任务', icon: Icons.assignment_outlined),
  activity('activity', label: '动态', icon: Icons.notifications_none_rounded),
  team('team', label: '团队', icon: Icons.groups_outlined),
  localization('localization', label: '本土化', icon: Icons.language_rounded),
  keys('keys', label: '密钥', icon: Icons.vpn_key_outlined),
  mfa('mfa', label: '多因素', icon: Icons.security_outlined),
  security('security', label: '安全', icon: Icons.shield_outlined),
  theme('theme', label: '主题', icon: Icons.palette_outlined),
  profile('profile', label: '个人档案', icon: Icons.person_outline_rounded);

  const PlatformConsoleSection(
    this.routeId, {
    required this.label,
    required this.icon,
  });

  final String routeId;
  final String label;
  final IconData icon;
}

/// 平台 console 左侧主导航。
class PlatformSidebar extends StatelessWidget {
  const PlatformSidebar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.workbenchCount = 3,
  });

  final PlatformConsoleSection selected;
  final ValueChanged<PlatformConsoleSection> onSelected;
  final int workbenchCount;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: 208,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(right: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: RuQiSpacing.md),
        children: [
          for (final section in PlatformConsoleSection.values)
            _SidebarItem(
              key: ValueKey('platform-nav-${section.name}'),
              section: section,
              selected: section == selected,
              count: section == PlatformConsoleSection.workbench
                  ? workbenchCount
                  : null,
              onTap: () => onSelected(section),
            ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
    super.key,
    required this.section,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final PlatformConsoleSection section;
  final bool selected;
  final VoidCallback onTap;
  final int? count;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final background = widget.selected
        ? colorScheme.primaryContainer
        : Colors.transparent;
    final foreground = widget.selected
        ? colorScheme.primary
        : _hovered
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: RuQiMotion.resolve(context, RuQiMotion.fast),
        curve: RuQiMotion.easeOut,
        margin: const EdgeInsets.symmetric(
          horizontal: RuQiSpacing.sm,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(8),
            hoverColor: Colors.transparent,
            focusColor: Colors.transparent,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: RuQiSpacing.sm,
                vertical: 10,
              ),
              child: Row(
                children: [
                  Icon(widget.section.icon, size: 18, color: foreground),
                  const SizedBox(width: RuQiSpacing.xs),
                  Expanded(
                    child: Text(
                      widget.section.label,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: foreground,
                        fontWeight: widget.selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  if (widget.count case final count?)
                    Text(
                      '$count',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: foreground,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
