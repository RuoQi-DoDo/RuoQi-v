// 团队列表表格标题与数据行。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../models/team_models.dart';

class TeamColumn extends StatelessWidget {
  const TeamColumn(this.label, {super.key, required this.flex});

  final String label;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class TeamRow extends StatelessWidget {
  const TeamRow({
    super.key,
    required this.team,
    required this.showDivider,
    required this.selected,
    required this.onSelected,
    required this.onAction,
  });

  final TeamItem team;
  final bool showDivider;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: 9,
      ),
      decoration: BoxDecoration(
        color: selected ? theme.colorScheme.surfaceContainerLow : null,
        border: showDivider
            ? Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              )
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Checkbox(value: selected, onChanged: (v) => onSelected(v!)),
          ),
          Expanded(
            flex: 24,
            child: Row(
              children: [
                AccountAvatar(label: team.name, color: team.accent, size: 32),
                const SizedBox(width: RuQiSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        team.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        team.organization,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 18,
            child: Text(
              team.id,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(flex: 10, child: Text('${team.applications}')),
          Expanded(flex: 10, child: Text('${team.projects}')),
          Expanded(
            flex: 14,
            child: Text(
              team.lastAccess,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
          ),
          Expanded(
            flex: 15,
            child: Text(
              team.role,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: team.role == '所有者' || team.role == '管理员'
                    ? context.accountPrimary
                    : muted,
              ),
            ),
          ),
          Expanded(
            flex: 9,
            child: PopupMenuButton<String>(
              tooltip: '团队操作',
              icon: Icon(Icons.more_horiz_rounded, size: 18, color: muted),
              onSelected: onAction,
              itemBuilder: (_) => const [
                PopupMenuItem(value: '管理', child: Text('管理团队')),
                PopupMenuItem(value: '团队设置', child: Text('团队设置')),
                PopupMenuItem(value: '克隆成员', child: Text('克隆成员')),
                PopupMenuItem(value: '离开', child: Text('离开团队')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
