import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

/// 平台主控制台左侧导航宽度，其他控制台侧栏复用该尺寸。
const double platformConsoleSidebarWidth = 208;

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

class _PlatformSidebarGroup {
  const _PlatformSidebarGroup(this.label, this.sections);

  final String label;
  final List<PlatformConsoleSection> sections;
}

const _platformSidebarGroups = [
  _PlatformSidebarGroup('业务', [
    PlatformConsoleSection.tasks,
    PlatformConsoleSection.activity,
    PlatformConsoleSection.team,
  ]),
  _PlatformSidebarGroup('账号', [
    PlatformConsoleSection.keys,
    PlatformConsoleSection.mfa,
    PlatformConsoleSection.security,
  ]),
  _PlatformSidebarGroup('个人', [
    PlatformConsoleSection.localization,
    PlatformConsoleSection.theme,
    PlatformConsoleSection.profile,
  ]),
];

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
    final theme = Theme.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final groupColor =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        colorScheme.onSurfaceVariant;
    return Container(
      width: platformConsoleSidebarWidth,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(right: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 12),
        children: [
          _SidebarItem(
            key: ValueKey(
              'platform-nav-${PlatformConsoleSection.workbench.name}',
            ),
            section: PlatformConsoleSection.workbench,
            selected: selected == PlatformConsoleSection.workbench,
            count: workbenchCount,
            onTap: () => onSelected(PlatformConsoleSection.workbench),
          ),
          for (final group in _platformSidebarGroups) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 16, 2),
              child: Text(
                group.label,
                style: zh(
                  theme.textTheme.labelSmall!.copyWith(
                    color: groupColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            for (final section in group.sections)
              _SidebarItem(
                key: ValueKey('platform-nav-${section.name}'),
                section: section,
                selected: section == selected,
                onTap: () => onSelected(section),
              ),
          ],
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
          vertical: 1,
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
                vertical: 8,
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
