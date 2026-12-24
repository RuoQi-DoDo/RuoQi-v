import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 团队设置（运营后台）——按团队维护基础资料、安全策略和操作记录。
class TeamSettingsPage extends StatelessWidget {
  const TeamSettingsPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('团队设置')),
      body: TeamSettingsBody(store: store),
    );
  }
}

/// 团队设置正文（供运营后台对话框右侧内容区内嵌展示）。
class TeamSettingsBody extends StatefulWidget {
  const TeamSettingsBody({super.key, this.store, this.initialTeamId});

  final OperationsStore? store;
  final String? initialTeamId;

  @override
  State<TeamSettingsBody> createState() => _TeamSettingsBodyState();
}

class _TeamSettingsBodyState extends State<TeamSettingsBody> {
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String? _selectedId;
  String _query = '';
  int _section = 0;
  String _defaultRole = '成员';
  bool _requireAdminMfa = true;
  int _inviteExpiryDays = 7;
  bool _allowJoinRequests = false;
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  List<OperationsTeam> get _filteredTeams {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _store.teams;
    return _store.teams
        .where(
          (team) =>
              team.name.toLowerCase().contains(query) ||
              team.customerName.toLowerCase().contains(query) ||
              team.owner.toLowerCase().contains(query) ||
              team.id.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  OperationsTeam? get _selected {
    if (_store.teams.isEmpty) return null;
    return _store.teams.firstWhere(
      (item) => item.id == _selectedId,
      orElse: () => _store.teams.first,
    );
  }

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _selectedId =
        widget.initialTeamId ??
        (_store.teams.isEmpty ? null : _store.teams.first.id);
    _loadSelected();
  }

  @override
  void didUpdateWidget(covariant TeamSettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store ||
        oldWidget.initialTeamId != widget.initialTeamId) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _selectedId =
          widget.initialTeamId ??
          (_store.teams.isEmpty ? null : _store.teams.first.id);
      _loadSelected();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  void _loadSelected() {
    final team = _selected;
    if (team == null) {
      _nameController.clear();
      _descriptionController.clear();
      return;
    }
    _nameController.text = team.name;
    _descriptionController.text = team.description;
    _defaultRole = team.defaultRole;
    _requireAdminMfa = team.requireAdminMfa;
    _inviteExpiryDays = team.inviteExpiryDays;
    _allowJoinRequests = team.allowJoinRequests;
  }

  void _selectTeam(OperationsTeam team) {
    setState(() {
      _selectedId = team.id;
      _loadSelected();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final selected = _selected;
        if (selected == null) {
          return const AccountEmptyState(
            icon: Icons.groups_outlined,
            title: '暂无可配置团队',
            description: '客户团队创建后，可在这里维护资料、安全策略与操作记录。',
          );
        }
        final teams = _filteredTeams;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '团队设置',
                description: '按团队维护名称、默认角色、安全策略与操作记录，配置会同步到客户侧团队管理。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final master = _buildTeamList(context, teams, selected);
                  final detail = _buildTeamDetail(context, selected);
                  if (constraints.maxWidth < 760) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        master,
                        const SizedBox(height: RuQiSpacing.md),
                        detail,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 300, child: master),
                      const SizedBox(width: RuQiSpacing.md),
                      Expanded(child: detail),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTeamList(
    BuildContext context,
    List<OperationsTeam> teams,
    OperationsTeam selected,
  ) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(RuQiSpacing.md),
            child: AccountSectionTitle(
              title: '客户团队',
              description: '共 ${_store.teams.length} 个团队',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.md,
              0,
              RuQiSpacing.md,
              RuQiSpacing.md,
            ),
            child: RuQiSearchField(
              key: const ValueKey('team-settings-search'),
              hintText: '搜索团队、客户、所有者或 ID',
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          const Divider(height: 1),
          if (teams.isEmpty)
            const AccountEmptyState(
              icon: Icons.search_off_rounded,
              title: '没有匹配的团队',
              description: '调整搜索关键词后重试。',
            )
          else
            for (final team in teams)
              _TeamSelectionTile(
                team: team,
                selected: team.id == selected.id,
                onTap: () => _selectTeam(team),
              ),
        ],
      ),
    );
  }

  Widget _buildTeamDetail(BuildContext context, OperationsTeam team) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Row(
            children: [
              AccountAvatar(label: team.name, size: 42),
              const SizedBox(width: RuQiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${team.id} · ${team.customerName} · 所有者 ${team.owner}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: accountMuted(context)),
                    ),
                  ],
                ),
              ),
              AccountStatusDot(
                label: team.status,
                color: accountGreen,
                filled: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        Wrap(
          spacing: RuQiSpacing.xs,
          runSpacing: RuQiSpacing.xs,
          children: [
            ChoiceChip(
              key: const ValueKey('team-settings-section-basic'),
              label: const Text('基本信息'),
              selected: _section == 0,
              onSelected: (_) => setState(() => _section = 0),
            ),
            ChoiceChip(
              key: const ValueKey('team-settings-section-security'),
              label: const Text('安全设置'),
              selected: _section == 1,
              onSelected: (_) => setState(() => _section = 1),
            ),
            ChoiceChip(
              key: const ValueKey('team-settings-section-logs'),
              label: const Text('操作日志'),
              selected: _section == 2,
              onSelected: (_) => setState(() => _section = 2),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AnimatedSwitcher(
          duration: RuQiMotion.resolve(context, RuQiMotion.fast),
          child: KeyedSubtree(
            key: ValueKey('team-settings-${team.id}-$_section'),
            child: switch (_section) {
              0 => _buildBasicInfo(context, team),
              1 => _buildSecurity(context, team),
              _ => _buildLogs(context, team),
            },
          ),
        ),
      ],
    );
  }

  Widget _buildBasicInfo(BuildContext context, OperationsTeam team) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '基本信息',
            description: '团队名称和描述会展示在客户侧团队列表与团队管理页面。',
          ),
          const SizedBox(height: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.xl,
            runSpacing: RuQiSpacing.sm,
            children: [
              AccountMetric(label: '成员', value: '${team.memberCount}'),
              AccountMetric(label: '订阅应用', value: '${team.appCount}'),
              AccountMetric(label: '项目', value: '${team.projectCount}'),
              AccountMetric(label: '默认角色', value: _defaultRole),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: RuQiSpacing.lg),
          RuQiTextField(
            key: const ValueKey('team-settings-name'),
            controller: _nameController,
            label: '团队名称',
            isRequired: true,
            hintText: '星云研发团队',
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextFormField(
            initialValue: team.id,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: '团队 ID',
              helperText: '团队 ID 由平台生成，用于客户侧深链接和权限隔离',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiTextField(
            key: const ValueKey('team-settings-description'),
            controller: _descriptionController,
            label: '团队描述',
            hintText: '负责公司内部系统研发与运维',
            maxLines: 3,
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiSelectField<String>(
            key: ValueKey('team-settings-default-role-${team.id}'),
            value: _defaultRole,
            label: '默认角色',
            options: const [
              RuQiSelectOption(value: '管理员', label: '管理员'),
              RuQiSelectOption(value: '成员', label: '成员'),
              RuQiSelectOption(value: '访客', label: '访客'),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _defaultRole = value);
            },
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: RuQiSpacing.xs,
            children: [
              AccountOutlineButton(
                label: '还原',
                onPressed: () => setState(_loadSelected),
              ),
              AccountPrimaryButton(label: '保存', onPressed: _saveBasic),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSecurity(BuildContext context, OperationsTeam team) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '安全设置',
            description: '控制团队管理员登录、邀请链接和成员加入申请策略。',
          ),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              key: const ValueKey('team-settings-require-mfa'),
              contentPadding: EdgeInsets.zero,
              title: const Text('管理员必须启用多因素认证'),
              subtitle: const Text('团队所有者与管理员登录时必须完成 MFA 校验'),
              value: _requireAdminMfa,
              onChanged: (value) => setState(() => _requireAdminMfa = value),
            ),
          ),
          const Divider(height: 1),
          Material(
            type: MaterialType.transparency,
            child: SwitchListTile(
              key: const ValueKey('team-settings-allow-join'),
              contentPadding: EdgeInsets.zero,
              title: const Text('允许成员提交加入申请'),
              subtitle: const Text('关闭后，只能由管理员通过邀请链接添加成员'),
              value: _allowJoinRequests,
              onChanged: (value) => setState(() => _allowJoinRequests = value),
            ),
          ),
          const Divider(height: 1),
          const SizedBox(height: RuQiSpacing.md),
          Text(
            '邀请链接有效期',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: RuQiSpacing.xs),
          Wrap(
            spacing: RuQiSpacing.xs,
            children: [
              for (final days in const [1, 7, 30])
                ChoiceChip(
                  label: Text('$days 天'),
                  selected: _inviteExpiryDays == days,
                  onSelected: (_) => setState(() => _inviteExpiryDays = days),
                ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Align(
            alignment: Alignment.centerRight,
            child: AccountPrimaryButton(
              label: '保存安全设置',
              onPressed: () => _saveSecurity(team),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogs(BuildContext context, OperationsTeam team) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.all(RuQiSpacing.lg),
            child: AccountSectionTitle(
              title: '操作日志',
              description: '记录团队设置、成员角色与安全策略的近期变更。',
            ),
          ),
          const Divider(height: 1),
          AccountInfoRow(
            icon: Icons.settings_outlined,
            title: '更新团队基础信息',
            description: '${team.owner} · 今天 10:24 · 修改团队名称与描述',
          ),
          const Divider(height: 1),
          AccountInfoRow(
            icon: Icons.security_outlined,
            title: '调整管理员 MFA 策略',
            description:
                '平台运营 · 昨天 16:18 · ${_requireAdminMfa ? '要求启用' : '允许暂不启用'}',
          ),
          const Divider(height: 1),
          AccountInfoRow(
            icon: Icons.person_add_alt_1_outlined,
            title: '邀请新成员',
            description: '${team.owner} · 2 天前 · 发送团队邀请链接',
          ),
        ],
      ),
    );
  }

  void _saveBasic() {
    final team = _selected;
    if (team == null) return;
    if (_nameController.text.trim().isEmpty) {
      showAccountToast(context, '团队名称不能为空');
      return;
    }
    _store.updateTeam(
      team.id,
      name: _nameController.text,
      description: _descriptionController.text,
      defaultRole: _defaultRole,
    );
    showAccountToast(context, '团队设置已保存');
  }

  void _saveSecurity(OperationsTeam team) {
    _store.updateTeam(
      team.id,
      requireAdminMfa: _requireAdminMfa,
      inviteExpiryDays: _inviteExpiryDays,
      allowJoinRequests: _allowJoinRequests,
    );
    showAccountToast(context, '团队安全设置已保存');
  }
}

class _TeamSelectionTile extends StatelessWidget {
  const _TeamSelectionTile({
    required this.team,
    required this.selected,
    required this.onTap,
  });

  final OperationsTeam team;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.md,
            vertical: RuQiSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primaryContainer
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              AccountAvatar(
                label: team.name,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 32,
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      team.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${team.customerName} · ${team.owner}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
