import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

/// 租户团队角色权限（运营后台）——业务静态页。
class TeamRolePermissionsPage extends StatelessWidget {
  const TeamRolePermissionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('角色权限')),
      body: const TeamRolePermissionsBody(),
    );
  }
}

/// 查看租户所属团队的角色、订阅应用与应用权限。
class TeamRolePermissionsBody extends StatefulWidget {
  const TeamRolePermissionsBody({super.key});

  @override
  State<TeamRolePermissionsBody> createState() =>
      _TeamRolePermissionsBodyState();
}

class _TeamRolePermissionsBodyState extends State<TeamRolePermissionsBody> {
  String _tenant = _tenantTeams.first.tenant;
  String _teamName = _tenantTeams.first.name;
  int _roleIndex = 0;
  int _subscriptionIndex = 0;

  List<_TenantTeam> get _teamsForTenant => [
    for (final team in _tenantTeams)
      if (team.tenant == _tenant) team,
  ];

  _TenantTeam get _selectedTeam => _teamsForTenant.firstWhere(
    (team) => team.name == _teamName,
    orElse: () => _teamsForTenant.first,
  );

  _TeamRole get _selectedRole {
    final roles = _selectedTeam.roles;
    return roles[_roleIndex.clamp(0, roles.length - 1)];
  }

  void _selectTenant(String? tenant) {
    if (tenant == null || tenant == _tenant) return;
    setState(() {
      _tenant = tenant;
      _teamName = _teamsForTenant.first.name;
      _roleIndex = 0;
      _subscriptionIndex = 0;
    });
  }

  void _selectTeam(String? teamName) {
    if (teamName == null || teamName == _teamName) return;
    setState(() {
      _teamName = teamName;
      _roleIndex = 0;
      _subscriptionIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final team = _selectedTeam;
    final role = _selectedRole;
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Text(
          '角色权限',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: RuQiSpacing.xs),
        Text(
          '查看租户所属团队的角色及订阅实例权限。每个团队可以订阅多个应用，'
          '店铺等应用还支持开通多个实例；团队可配置多个角色，'
          '并且有且仅有一个所有者。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _TeamSelector(
          tenant: _tenant,
          team: team,
          teamName: team.name,
          teams: _teamsForTenant,
          onTenantChanged: _selectTenant,
          onTeamChanged: _selectTeam,
        ),
        const SizedBox(height: RuQiSpacing.md),
        LayoutBuilder(
          builder: (context, constraints) {
            final roleList = _RoleList(
              team: team,
              selectedIndex: _roleIndex,
              onSelected: (index) => setState(() => _roleIndex = index),
            );
            final permissions = _RolePermissions(
              team: team,
              role: role,
              selectedSubscriptionIndex: _subscriptionIndex,
              onSubscriptionSelected: (index) {
                setState(() => _subscriptionIndex = index);
              },
            );
            if (constraints.maxWidth < 900) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  roleList,
                  const SizedBox(height: RuQiSpacing.md),
                  permissions,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 280, child: roleList),
                const SizedBox(width: RuQiSpacing.md),
                Expanded(child: permissions),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TeamSelector extends StatelessWidget {
  const _TeamSelector({
    required this.tenant,
    required this.team,
    required this.teamName,
    required this.teams,
    required this.onTenantChanged,
    required this.onTeamChanged,
  });

  final String tenant;
  final _TenantTeam team;
  final String teamName;
  final List<_TenantTeam> teams;
  final ValueChanged<String?> onTenantChanged;
  final ValueChanged<String?> onTeamChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: RuQiSpacing.md,
              runSpacing: RuQiSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 270,
                  child: DropdownMenu<String>(
                    key: ValueKey('tenant-$tenant'),
                    initialSelection: tenant,
                    label: const Text('所属租户'),
                    hintText: '搜索并选择租户',
                    leadingIcon: const Icon(Icons.domain_outlined, size: 18),
                    enableFilter: true,
                    enableSearch: true,
                    requestFocusOnTap: true,
                    menuHeight: 280,
                    expandedInsets: EdgeInsets.zero,
                    dropdownMenuEntries: [
                      for (final value in _tenants)
                        DropdownMenuEntry(value: value, label: value),
                    ],
                    onSelected: onTenantChanged,
                  ),
                ),
                SizedBox(
                  width: 240,
                  child: DropdownMenu<String>(
                    key: ValueKey('team-$tenant-$teamName'),
                    initialSelection: teamName,
                    label: const Text('团队'),
                    hintText: '搜索并选择团队',
                    leadingIcon: const Icon(Icons.groups_2_outlined, size: 18),
                    enableFilter: true,
                    enableSearch: true,
                    requestFocusOnTap: true,
                    menuHeight: 280,
                    expandedInsets: EdgeInsets.zero,
                    dropdownMenuEntries: [
                      for (final item in teams)
                        DropdownMenuEntry(value: item.name, label: item.name),
                    ],
                    onSelected: onTeamChanged,
                  ),
                ),
                Text(
                  '角色权限仅作用于当前团队及其已订阅应用。',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.md),
            Divider(
              height: 1,
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
            const SizedBox(height: RuQiSpacing.md),
            Wrap(
              key: const ValueKey('team-filter-summary'),
              spacing: RuQiSpacing.xl,
              runSpacing: RuQiSpacing.sm,
              children: [
                _SummaryValue(label: '团队角色', value: '${team.roles.length} 个'),
                _SummaryValue(label: '团队所有者', value: team.owner, badge: '唯一'),
                _SummaryValue(
                  label: '订阅应用',
                  value: '${team.applicationCount} 个',
                ),
                _SummaryValue(
                  label: '订阅实例',
                  value: '${team.subscriptionCount} 个',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryValue extends StatelessWidget {
  const _SummaryValue({required this.label, required this.value, this.badge});

  final String label;
  final String value;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(width: RuQiSpacing.xs),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  badge!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _RoleList extends StatelessWidget {
  const _RoleList({
    required this.team,
    required this.selectedIndex,
    required this.onSelected,
  });

  final _TenantTeam team;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RuQiSpacing.xs,
                RuQiSpacing.xs,
                RuQiSpacing.xs,
                RuQiSpacing.sm,
              ),
              child: Row(
                children: [
                  Text(
                    '角色（${team.roles.length}）',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '一个团队可配置多个角色',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            for (final (index, role) in team.roles.indexed)
              _RoleListItem(
                role: role,
                selected: index == selectedIndex,
                onTap: () => onSelected(index),
              ),
          ],
        ),
      ),
    );
  }
}

class _RoleListItem extends StatelessWidget {
  const _RoleListItem({
    required this.role,
    required this.selected,
    required this.onTap,
  });

  final _TeamRole role;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(
          horizontal: RuQiSpacing.sm,
          vertical: RuQiSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.primaryContainer
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: selected
                  ? theme.colorScheme.primary.withValues(alpha: 0.12)
                  : theme.colorScheme.surfaceContainerHigh,
              child: Icon(
                role.isOwner
                    ? Icons.workspace_premium_outlined
                    : Icons.badge_outlined,
                size: 16,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          role.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: selected
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (role.isOwner) ...[
                        const SizedBox(width: RuQiSpacing.xs),
                        Text(
                          '唯一所有者',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${role.members} 名成员 · ${role.description}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RolePermissions extends StatelessWidget {
  const _RolePermissions({
    required this.team,
    required this.role,
    required this.selectedSubscriptionIndex,
    required this.onSubscriptionSelected,
  });

  final _TenantTeam team;
  final _TeamRole role;
  final int selectedSubscriptionIndex;
  final ValueChanged<int> onSubscriptionSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subscription =
        team.subscriptions[selectedSubscriptionIndex.clamp(
          0,
          team.subscriptions.length - 1,
        )];
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '${role.name} · 应用权限',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Chip(
                  label: Text(role.isOwner ? '所有者唯一' : '${role.members} 名成员'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Text(
              role.description,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (role.isOwner) ...[
              const SizedBox(height: RuQiSpacing.md),
              Container(
                padding: const EdgeInsets.all(RuQiSpacing.sm),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(
                    alpha: 0.55,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    Expanded(
                      child: Text(
                        '所有者拥有团队全部订阅应用的最高权限，且每个团队仅允许一名所有者。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: RuQiSpacing.md),
            Text(
              '订阅实例',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            _SubscriptionSelector(
              subscriptions: team.subscriptions,
              selectedIndex: selectedSubscriptionIndex,
              onSelected: onSubscriptionSelected,
            ),
            const SizedBox(height: RuQiSpacing.sm),
            _ApplicationPermissions(subscription: subscription, role: role),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionSelector extends StatelessWidget {
  const _SubscriptionSelector({
    required this.subscriptions,
    required this.selectedIndex,
    required this.onSelected,
  });

  static const int maxVisibleTabs = 6;

  final List<_AppSubscription> subscriptions;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (subscriptions.length <= maxVisibleTabs) {
      return Wrap(
        spacing: RuQiSpacing.xs,
        runSpacing: RuQiSpacing.xs,
        children: [
          for (final (index, item) in subscriptions.indexed)
            ChoiceChip(
              key: ValueKey('subscription-tab-$index'),
              avatar: Icon(_applicationIcon(item.application), size: 16),
              label: Text('${item.application} · ${item.name}'),
              selected: index == selectedIndex,
              onSelected: (_) => onSelected(index),
              visualDensity: VisualDensity.compact,
            ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SizedBox(
          width: constraints.maxWidth.clamp(0, 560),
          child: DropdownMenu<String>(
            key: ValueKey(
              'subscription-search-$selectedIndex-${subscriptions.length}',
            ),
            initialSelection: '$selectedIndex',
            hintText: '输入应用或实例名称搜索',
            leadingIcon: const Icon(Icons.search, size: 18),
            trailingIcon: const Icon(Icons.arrow_drop_down),
            enableFilter: true,
            enableSearch: true,
            requestFocusOnTap: true,
            menuHeight: 320,
            expandedInsets: EdgeInsets.zero,
            dropdownMenuEntries: [
              for (final (index, item) in subscriptions.indexed)
                DropdownMenuEntry(
                  value: '$index',
                  label: '${item.application} · ${item.name}',
                ),
            ],
            onSelected: (value) {
              if (value != null) onSelected(int.parse(value));
            },
          ),
        );
      },
    );
  }
}

class _ApplicationPermissions extends StatelessWidget {
  const _ApplicationPermissions({
    required this.subscription,
    required this.role,
  });

  final _AppSubscription subscription;
  final _TeamRole role;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final modules =
        _applicationModules[subscription.application] ?? const <String>[];
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: RuQiSpacing.sm,
              vertical: RuQiSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(8),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _applicationIcon(subscription.application),
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subscription.application,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        subscription.instanceLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        subscription.name,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '已订阅',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const _PermissionHeader(),
          for (final (index, module) in modules.indexed)
            _PermissionRow(
              module: module,
              canEdit: _canEdit(role, module),
              showDivider: index != modules.length - 1,
            ),
        ],
      ),
    );
  }

  bool _canEdit(_TeamRole role, String module) {
    if (role.isOwner || role.name == '管理员') return true;
    if (role.name == '项目管理员') {
      return module != '营销' && module != '结算';
    }
    return false;
  }
}

class _PermissionHeader extends StatelessWidget {
  const _PermissionHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.sm,
        vertical: RuQiSpacing.xs,
      ),
      child: Row(
        children: [
          Expanded(flex: 3, child: Text('功能模块', style: style)),
          Expanded(child: Text('查看', style: style)),
          Expanded(child: Text('编辑', style: style)),
        ],
      ),
    );
  }
}

class _PermissionRow extends StatelessWidget {
  const _PermissionRow({
    required this.module,
    required this.canEdit,
    required this.showDivider,
  });

  final String module;
  final bool canEdit;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.sm,
        vertical: 5,
      ),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                top: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            )
          : null,
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              module,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Icon(
              Icons.check_circle_outline,
              size: 17,
              color: theme.colorScheme.primary,
            ),
          ),
          Expanded(
            child: Icon(
              canEdit
                  ? Icons.check_circle_outline
                  : Icons.remove_circle_outline,
              size: 17,
              color: canEdit
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _TenantTeam {
  _TenantTeam({
    required this.tenant,
    required this.name,
    required this.owner,
    required this.subscriptions,
    required this.roles,
  }) : assert(
         roles.where((role) => role.isOwner).length == 1,
         '每个团队必须有且仅有一个所有者',
       );

  final String tenant;
  final String name;
  final String owner;
  final List<_AppSubscription> subscriptions;
  final List<_TeamRole> roles;

  int get applicationCount =>
      {for (final subscription in subscriptions) subscription.application}
          .length;

  int get subscriptionCount => subscriptions.length;
}

class _AppSubscription {
  const _AppSubscription({required this.application, required this.name});

  final String application;
  final String name;

  String get instanceLabel => _applicationInstanceLabel(application);
}

class _TeamRole {
  const _TeamRole({
    required this.name,
    required this.members,
    required this.description,
    this.isOwner = false,
  });

  final String name;
  final int members;
  final String description;
  final bool isOwner;
}

const _ownerRole = _TeamRole(
  name: '所有者',
  members: 1,
  description: '团队全部权限',
  isOwner: true,
);
const _adminRole = _TeamRole(
  name: '管理员',
  members: 2,
  description: '除所有者权限外的管理能力',
);
const _projectAdminRole = _TeamRole(
  name: '项目管理员',
  members: 3,
  description: '管理团队所属项目',
);
const _memberRole = _TeamRole(name: '成员', members: 8, description: '参与团队日常协作');
const _visitorRole = _TeamRole(name: '访客', members: 2, description: '只读访问授权内容');

final List<_TenantTeam> _tenantTeams = [
  _TenantTeam(
    tenant: '星云科技有限公司',
    name: '星云研发团队',
    owner: '张伟',
    subscriptions: const [
      _AppSubscription(application: 'RuoQi 商城', name: '星云旗舰店'),
      _AppSubscription(application: 'RuoQi 商城', name: '星云海外店'),
      _AppSubscription(application: 'RuoQi WMS', name: '星云主仓'),
      _AppSubscription(application: 'RuoQi TMS', name: '星云配送中心'),
    ],
    roles: const [
      _ownerRole,
      _adminRole,
      _projectAdminRole,
      _memberRole,
      _visitorRole,
    ],
  ),
  _TenantTeam(
    tenant: '星云科技有限公司',
    name: '星云运营团队',
    owner: '李娜',
    subscriptions: const [
      _AppSubscription(application: 'RuoQi 商城', name: '星云精选店'),
      _AppSubscription(application: 'RuoQi 商城', name: '星云会员店'),
      _AppSubscription(application: 'RuoQi 商城', name: '星云海外店'),
      _AppSubscription(application: 'RuoQi 商城', name: '星云直播店'),
      _AppSubscription(application: 'RuoQi 商城', name: '星云礼品店'),
      _AppSubscription(application: 'RuoQi TMS', name: '星云运营线路'),
      _AppSubscription(application: 'RuoQi TMS', name: '星云华南线路'),
    ],
    roles: const [_ownerRole, _adminRole, _memberRole, _visitorRole],
  ),
  _TenantTeam(
    tenant: '蓝海贸易有限公司',
    name: '蓝海仓储团队',
    owner: '王强',
    subscriptions: const [
      _AppSubscription(application: 'RuoQi WMS', name: '蓝海主仓'),
      _AppSubscription(application: 'RuoQi WMS', name: '蓝海保税仓'),
    ],
    roles: const [_ownerRole, _projectAdminRole, _memberRole],
  ),
];

final List<String> _tenants = <String>{
  for (final team in _tenantTeams) team.tenant,
}.toList();

const _applicationModules = <String, List<String>>{
  'RuoQi 商城': ['商品', '订单', '营销'],
  'RuoQi WMS': ['入库', '出库', '库存'],
  'RuoQi TMS': ['运输订单', '调度', '结算'],
};

IconData _applicationIcon(String application) {
  return switch (application) {
    'RuoQi 商城' => Icons.storefront_outlined,
    'RuoQi WMS' => Icons.warehouse_outlined,
    'RuoQi TMS' => Icons.local_shipping_outlined,
    _ => Icons.apps_outlined,
  };
}

String _applicationInstanceLabel(String application) {
  return switch (application) {
    'RuoQi 商城' => '店铺',
    'RuoQi WMS' => '仓库',
    'RuoQi TMS' => '运输组织',
    _ => '实例',
  };
}
