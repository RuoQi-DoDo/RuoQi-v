// 团队工作区侧栏及团队切换。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../models/team_models.dart';

class TeamManagementSidebar extends StatelessWidget {
  const TeamManagementSidebar({
    super.key,
    required this.selected,
    required this.teams,
    required this.selectedTeamIndex,
    required this.onTeamSelected,
    required this.onSelected,
    required this.onCloneMembers,
    required this.onCleanInvites,
    required this.onTransfer,
    required this.onDissolve,
  });

  final int selected;
  final List<TeamItem> teams;
  final int selectedTeamIndex;
  final ValueChanged<int> onTeamSelected;
  final ValueChanged<int> onSelected;
  final VoidCallback onCloneMembers;
  final VoidCallback onCleanInvites;
  final VoidCallback onTransfer;
  final VoidCallback onDissolve;

  static const _items = [
    (Icons.folder_copy_outlined, '团队项目'),
    (Icons.assignment_turned_in_outlined, '团队申请'),
    (Icons.fact_check_outlined, '审批管理'),
    (Icons.admin_panel_settings_outlined, '角色权限'),
    (Icons.vpn_key_outlined, 'API 密钥'),
    (Icons.people_outline_rounded, '成员管理'),
    (Icons.settings_outlined, '团队设置'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currentTeam = teams[selectedTeamIndex];
    return Container(
      width: 208,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 12, 14),
            child: _TeamSwitcher(
              teams: teams,
              selectedIndex: selectedTeamIndex,
              currentTeam: currentTeam,
              onSelected: onTeamSelected,
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: RuQiSpacing.md),
              children: [
                for (final (index, item) in _items.indexed)
                  _TeamSidebarItem(
                    key: ValueKey('team-management-nav-$index'),
                    icon: item.$1,
                    label: item.$2,
                    selected: selected == index,
                    onTap: () => onSelected(index),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(10, 12, 10, 16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Column(
              children: [
                _SidebarTextAction(label: '克隆成员到其它团队', onTap: onCloneMembers),
                _SidebarTextAction(label: '清理邀请链接', onTap: onCleanInvites),
                _SidebarTextAction(label: '移交团队', onTap: onTransfer),
                _SidebarTextAction(
                  label: '解散团队',
                  onTap: onDissolve,
                  danger: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TeamSwitcher extends StatefulWidget {
  const _TeamSwitcher({
    required this.teams,
    required this.selectedIndex,
    required this.currentTeam,
    required this.onSelected,
  });

  final List<TeamItem> teams;
  final int selectedIndex;
  final TeamItem currentTeam;
  final ValueChanged<int> onSelected;

  @override
  State<_TeamSwitcher> createState() => _TeamSwitcherState();
}

class _TeamSwitcherState extends State<_TeamSwitcher> {
  final MenuController _menuController = MenuController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return MenuAnchor(
      controller: _menuController,
      alignmentOffset: const Offset(0, 6),
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(6),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(RuQiSpacing.xs)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        for (final (index, team) in widget.teams.indexed)
          MenuItemButton(
            key: ValueKey('team-switch-option-$index'),
            onPressed: () {
              _menuController.close();
              widget.onSelected(index);
            },
            leadingIcon: SizedBox(
              width: 18,
              child: index == widget.selectedIndex
                  ? Icon(Icons.check_rounded, size: 16, color: colors.primary)
                  : null,
            ),
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size(250, 48)),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
              ),
              backgroundColor: WidgetStatePropertyAll(
                index == widget.selectedIndex
                    ? colors.primaryContainer
                    : Colors.transparent,
              ),
              foregroundColor: WidgetStatePropertyAll(
                index == widget.selectedIndex
                    ? colors.primary
                    : colors.onSurface,
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            child: Row(
              children: [
                AccountAvatar(label: team.name, color: team.accent, size: 28),
                const SizedBox(width: RuQiSpacing.sm),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: index == widget.selectedIndex
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                      Text(
                        team.organization,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
      builder: (context, controller, child) => Tooltip(
        message: '切换团队',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: controller.isOpen ? controller.close : controller.open,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  AccountAvatar(
                    label: widget.currentTeam.name,
                    color: widget.currentTeam.accent,
                    size: 28,
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.currentTeam.name,
                          key: const ValueKey('team-switcher-current-name'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.currentTeam.projects} 项目 & ${widget.currentTeam.applications} 应用',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: accountMuted(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: accountMuted(context),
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

class _TeamSidebarItem extends StatefulWidget {
  const _TeamSidebarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_TeamSidebarItem> createState() => _TeamSidebarItemState();
}

class _TeamSidebarItemState extends State<_TeamSidebarItem> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final foreground = widget.selected
        ? colorScheme.onPrimaryContainer
        : _hovered
        ? colorScheme.onSurface
        : colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.sm,
        vertical: 2,
      ),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: RuQiMotion.resolve(context, RuQiMotion.fast),
          curve: RuQiMotion.easeOut,
          decoration: BoxDecoration(
            color: widget.selected
                ? colorScheme.primaryContainer
                : Colors.transparent,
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
                  horizontal: RuQiSpacing.xs,
                  vertical: 10,
                ),
                child: Row(
                  children: [
                    Icon(
                      widget.icon,
                      size: 18,
                      color: widget.selected ? colorScheme.primary : foreground,
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    Expanded(
                      child: Text(
                        widget.label,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foreground,
                          fontWeight: widget.selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarTextAction extends StatelessWidget {
  const _SidebarTextAction({
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall?.copyWith(
            color: danger
                ? theme.colorScheme.error
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
