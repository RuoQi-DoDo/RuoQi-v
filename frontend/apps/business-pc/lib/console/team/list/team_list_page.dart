// 团队列表页。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../../workspace_store.dart';
import '../models/team_models.dart';
import '../management/team_management_dialog.dart';
import 'dialogs/create_team_dialog.dart';
import 'widgets/team_table.dart';

class TeamListPage extends StatefulWidget {
  const TeamListPage({super.key, this.consoleStore, this.onManageTeam});

  final BusinessConsoleStore? consoleStore;

  /// URL 路由模式下打开团队管理；为空时使用内置弹窗。
  final ValueChanged<TeamItem>? onManageTeam;

  @override
  State<TeamListPage> createState() => _TeamListPageState();
}

class _TeamListPageState extends State<TeamListPage> {
  final _searchController = TextEditingController();
  late BusinessConsoleStore _store;
  late bool _ownsStore;
  String _query = '';
  int _status = 0;
  final _selectedTeams = <String>{};

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.consoleStore == null;
    _store = widget.consoleStore ?? BusinessConsoleStore();
  }

  @override
  void didUpdateWidget(covariant TeamListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.consoleStore != widget.consoleStore) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.consoleStore == null;
      _store = widget.consoleStore ?? BusinessConsoleStore();
      _selectedTeams.clear();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  List<TeamItem> _filterTeams() {
    if (_status == 1) return const [];
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _store.teams;
    return _store.teams
        .where(
          (team) =>
              team.name.toLowerCase().contains(query) ||
              team.id.toLowerCase().contains(query) ||
              team.organization.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final teams = _filterTeams();
        final allSelected =
            teams.isNotEmpty &&
            teams.every((team) => _selectedTeams.contains(team.id));
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '团队',
                description: '查看你参与的团队、应用和项目。',
                actions: [
                  AccountSearch(
                    labelText: '团队名称',
                    hintText: '名称 / 账号 / 邮件 / 手机号',
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                  ),
                  ChoiceChip(
                    label: const Text('活跃'),
                    selected: _status == 0,
                    avatar: const Icon(
                      Icons.radio_button_checked_rounded,
                      size: 15,
                    ),
                    onSelected: (_) => setState(() => _status = 0),
                  ),
                  ChoiceChip(
                    label: const Text('离开'),
                    selected: _status == 1,
                    avatar: const Icon(
                      Icons.radio_button_off_rounded,
                      size: 15,
                    ),
                    onSelected: (_) => setState(() => _status = 1),
                  ),
                  AccountPrimaryButton(
                    label: '新建团队',
                    icon: Icons.add_rounded,
                    onPressed: _createTeam,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: RuQiSpacing.lg,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: Theme.of(context).colorScheme.outlineVariant,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 36,
                            child: Checkbox(
                              value: allSelected,
                              onChanged: (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedTeams.addAll(
                                      teams.map((team) => team.id),
                                    );
                                  } else {
                                    for (final team in teams) {
                                      _selectedTeams.remove(team.id);
                                    }
                                  }
                                });
                              },
                            ),
                          ),
                          const TeamColumn('团队名称', flex: 25),
                          const TeamColumn('团队 ID', flex: 16),
                          const TeamColumn('我参与的应用', flex: 16),
                          const TeamColumn('我参与的项目', flex: 16),
                          const TeamColumn('我在团队中的角色', flex: 15),
                          const TeamColumn('最后一次访问', flex: 12),
                          const TeamColumn('', flex: 5),
                        ],
                      ),
                    ),
                    if (teams.isEmpty)
                      AccountEmptyState(
                        icon: Icons.groups_outlined,
                        title: _status == 1 ? '暂无已离开团队' : '团队-缺省页',
                        description: _status == 1
                            ? '离开后的团队会从活跃列表移除。'
                            : '没有找到团队。可以调整搜索条件，或通过邀请链接加入团队。',
                      )
                    else
                      for (final (index, team) in teams.indexed)
                        TeamRow(
                          team: team,
                          showDivider: index != teams.length - 1,
                          selected: _selectedTeams.contains(team.id),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                _selectedTeams.add(team.id);
                              } else {
                                _selectedTeams.remove(team.id);
                              }
                            });
                          },
                          onAction: (action) => _handleAction(team, action),
                        ),
                  ],
                ),
              ),
              const SizedBox(height: RuQiSpacing.sm),
              AccountPagination(
                total: teams.length,
                selectedCount: _selectedTeams.length,
                onClearSelection: () => setState(_selectedTeams.clear),
                onBatchAction: _touchSelectedTeams,
              ),
            ],
          ),
        );
      },
    );
  }

  void _touchSelectedTeams() {
    if (_selectedTeams.isEmpty) {
      showAccountToast(context, '请先选择团队');
      return;
    }
    _store.touchTeams(_selectedTeams);
    setState(_selectedTeams.clear);
    showAccountToast(context, '已更新所选团队的最近访问时间');
  }

  void _handleAction(TeamItem team, String action) {
    switch (action) {
      case '管理':
        if (widget.onManageTeam case final onManageTeam?) {
          onManageTeam(team);
          return;
        }
        final teamIndex = _store.teams.indexWhere((item) => item.id == team.id);
        TeamManagementDialog.show(
          context,
          consoleStore: _store,
          initialTeamIndex: teamIndex < 0 ? 0 : teamIndex,
        );
        return;
      case '团队设置':
        _editTeam(team);
        return;
      case '克隆成员':
        _cloneMembers(team);
        return;
      case '离开':
        _leaveTeam(team);
        return;
    }
  }

  Future<void> _editTeam(TeamItem team) async {
    var name = team.name;
    var organization = team.organization;
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${team.name} · 团队设置'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('team-list-settings-name'),
                initialValue: name,
                decoration: const InputDecoration(labelText: '团队名称'),
                onChanged: (value) => name = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                initialValue: organization,
                decoration: const InputDecoration(labelText: '所属组织'),
                onChanged: (value) => organization = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                initialValue: team.id,
                readOnly: true,
                decoration: const InputDecoration(labelText: '团队 ID'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '保存',
            onPressed: () {
              final nextName = name.trim();
              if (nextName.isEmpty) {
                showAccountToast(dialogContext, '团队名称不能为空');
                return;
              }
              Navigator.of(dialogContext).pop((nextName, organization.trim()));
            },
          ),
        ],
      ),
    );
    if (result == null || !mounted) return;
    _store.updateTeam(team.id, name: result.$1, organization: result.$2);
    showAccountToast(context, '团队设置已保存');
  }

  void _cloneMembers(TeamItem team) {
    final targets = _store.teams
        .where((item) => item.id != team.id)
        .toList(growable: false);
    if (targets.isEmpty) {
      showAccountToast(context, '没有可克隆到的其它团队');
      return;
    }
    var targetId = targets.first.id;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('克隆成员 · ${team.name}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                RuQiSelectField<String>(
                  value: targetId,
                  label: '目标团队',
                  options: [
                    for (final target in targets)
                      RuQiSelectOption(value: target.id, label: target.name),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => targetId = value);
                    }
                  },
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  '只会补充目标团队中不存在的成员，不会重复添加。',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            AccountPrimaryButton(
              label: '开始克隆',
              onPressed: () {
                Navigator.of(dialogContext).pop();
                final target = targets.firstWhere(
                  (item) => item.id == targetId,
                );
                showAccountToast(context, '成员已克隆到 ${target.name}');
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _leaveTeam(TeamItem team) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '离开团队',
      message: '确定离开“${team.name}”吗？离开后将无法继续访问团队项目和成员。',
      confirmLabel: '离开团队',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    _store.leaveTeam(team.id);
    _selectedTeams.remove(team.id);
    showAccountToast(context, '已离开 ${team.name}');
  }

  Future<void> _createTeam() async {
    final result = await showDialog<NewTeamValue>(
      context: context,
      builder: (_) => const CreateTeamDialog(),
    );
    if (result == null || !mounted) return;
    final team = _store.createTeam(
      name: result.name,
      accent: context.accountPrimary,
    );
    showAccountToast(context, '团队 ${team.name} 已创建');
  }
}
