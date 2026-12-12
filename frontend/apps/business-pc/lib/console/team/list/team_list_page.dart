// 团队列表页。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../data/team_fixtures.dart';
import '../models/team_models.dart';
import '../management/team_management_dialog.dart';
import 'dialogs/create_team_dialog.dart';
import 'widgets/team_table.dart';

class TeamListPage extends StatefulWidget {
  const TeamListPage({super.key, this.onManageTeam});

  /// URL 路由模式下打开团队管理；为空时使用内置弹窗。
  final ValueChanged<TeamItem>? onManageTeam;

  @override
  State<TeamListPage> createState() => _TeamListPageState();
}

class _TeamListPageState extends State<TeamListPage> {
  final _searchController = TextEditingController();
  String _query = '';
  int _status = 0;
  final _selectedTeams = <String>{};
  late final List<TeamItem> _teams = List.of(initialTeams);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TeamItem> get _filteredTeams {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _teams;
    return _teams
        .where(
          (team) =>
              team.name.toLowerCase().contains(query) ||
              team.id.toLowerCase().contains(query) ||
              team.organization.toLowerCase().contains(query),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final teams = _filteredTeams;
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
                avatar: const Icon(Icons.radio_button_off_rounded, size: 15),
                onSelected: (_) => setState(() => _status = 1),
              ),
              AccountPrimaryButton(
                label: '新建团队',
                icon: Icons.add_rounded,
                onPressed: () => _createTeam(context),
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
                  const AccountEmptyState(
                    icon: Icons.groups_outlined,
                    title: '团队-缺省页',
                    description: '没有找到团队。可以调整搜索条件，或通过邀请链接加入团队。',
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
                      onAction: (action) =>
                          _handleAction(context, team, action),
                    ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          AccountPagination(
            total: teams.length,
            selectedCount: _selectedTeams.length,
            onClearSelection: () => setState(_selectedTeams.clear),
            onBatchAction: () => showAccountToast(context, '批量操作已执行'),
          ),
        ],
      ),
    );
  }

  void _handleAction(BuildContext context, TeamItem team, String action) {
    switch (action) {
      case '管理':
        if (widget.onManageTeam case final onManageTeam?) {
          onManageTeam(team);
          return;
        }
        TeamManagementDialog.show(context);
        return;
      case '团队设置':
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text('${team.name} · 团队设置'),
            content: SizedBox(
              width: 460,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: TextEditingController(text: team.name),
                    decoration: const InputDecoration(labelText: '团队名称'),
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  TextField(
                    controller: TextEditingController(text: team.id),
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
                  Navigator.of(dialogContext).pop();
                  showAccountToast(context, '团队设置已保存');
                },
              ),
            ],
          ),
        );
        return;
      case '克隆成员':
        showAccountToast(context, '已打开成员克隆流程');
        return;
      case '离开':
        showAccountConfirmDialog(
          context,
          title: '离开团队',
          message: '确定离开“${team.name}”吗？',
          confirmLabel: '离开团队',
          danger: true,
        );
        return;
    }
  }

  Future<void> _createTeam(BuildContext context) async {
    final result = await showDialog<NewTeamValue>(
      context: context,
      builder: (_) => const CreateTeamDialog(),
    );
    if (result == null || !mounted || !context.mounted) return;
    setState(() {
      _teams.insert(
        0,
        TeamItem(
          name: result.name,
          id: 'team_${_teams.length + 1}',
          organization: '深圳XX有限责任公司',
          applications: 0,
          projects: 0,
          lastAccess: '刚刚',
          role: '所有者',
          accent: context.accountPrimary,
        ),
      );
    });
    showAccountToast(context, '团队 ${result.name} 已创建');
  }
}
