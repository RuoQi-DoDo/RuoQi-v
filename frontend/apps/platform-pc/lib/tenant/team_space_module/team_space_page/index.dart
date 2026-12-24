import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../team_settings_page/index.dart';

/// 客户团队（运营后台）——查看客户下属团队空间、所有者与资源规模。
class TeamSpacePage extends StatelessWidget {
  const TeamSpacePage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户团队')),
      body: TeamSpaceBody(store: store),
    );
  }
}

/// 客户团队正文（供运营后台对话框右侧内容区内嵌展示）。
class TeamSpaceBody extends StatefulWidget {
  const TeamSpaceBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TeamSpaceBody> createState() => _TeamSpaceBodyState();
}

class _TeamSpaceBodyState extends State<TeamSpaceBody> {
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String _query = '';
  String _customerName = '全部客户';

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
  }

  @override
  void didUpdateWidget(covariant TeamSpaceBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final teams = _store.teams
            .where(
              (team) =>
                  (_customerName == '全部客户' ||
                      team.customerName == _customerName) &&
                  _matches(team, _query),
            )
            .toList(growable: false);
        final totalMembers = _store.teams.fold<int>(
          0,
          (sum, team) => sum + team.memberCount,
        );
        final totalApps = _store.teams.fold<int>(
          0,
          (sum, team) => sum + team.appCount,
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '团队空间',
                description: '查看各客户下属团队、团队所有者、成员规模和已订阅应用。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '团队总数',
                    value: '${_store.teams.length}',
                    note: '跨客户空间的团队',
                    highlight: true,
                  ),
                  ReviewMetricCard(
                    label: '成员覆盖',
                    value: '$totalMembers',
                    note: '团队内成员关系合计',
                  ),
                  ReviewMetricCard(
                    label: '订阅实例',
                    value: '$totalApps',
                    note: '团队关联应用实例',
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(RuQiSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AccountSectionTitle(
                            title: '客户团队列表',
                            description:
                                '筛选结果 ${teams.length} 条 · 共 '
                                '${_store.teams.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RuQiSearchField(
                                  hintText: '搜索团队、客户、所有者或团队 ID',
                                  controller: _searchController,
                                  onChanged: (value) =>
                                      setState(() => _query = value.trim()),
                                ),
                              ),
                              const SizedBox(width: RuQiSpacing.md),
                              SizedBox(
                                width: 250,
                                child: DropdownMenu<String>(
                                  key: ValueKey('team-space-$_customerName'),
                                  initialSelection: _customerName,
                                  label: const Text('客户'),
                                  enableFilter: true,
                                  enableSearch: true,
                                  expandedInsets: EdgeInsets.zero,
                                  dropdownMenuEntries: [
                                    const DropdownMenuEntry(
                                      value: '全部客户',
                                      label: '全部客户',
                                    ),
                                    for (final customer in _store.customers)
                                      DropdownMenuEntry(
                                        value: customer.name,
                                        label: customer.name,
                                      ),
                                  ],
                                  onSelected: (value) {
                                    if (value != null) {
                                      setState(() => _customerName = value);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (teams.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.groups_outlined,
                        title: '暂无符合条件的团队',
                        description: '调整客户筛选或搜索关键词后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [24, 22, 15, 13, 14, 12],
                        labels: ['团队', '所属客户', '所有者', '成员', '应用 / 项目', '操作'],
                      ),
                      for (final (index, team) in teams.indexed)
                        AccountTableRow(
                          key: ValueKey('team-space-row-${team.id}'),
                          flex: const [24, 22, 15, 13, 14, 12],
                          showDivider: index != teams.length - 1,
                          cells: [
                            Row(
                              children: [
                                AccountAvatar(label: team.name, size: 28),
                                const SizedBox(width: RuQiSpacing.xs),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        team.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        team.id,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              team.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(team.owner),
                            Text('${team.memberCount} 人'),
                            Text(
                              '${team.appCount} 应用 · ${team.projectCount} 项目',
                            ),
                            RuQiRowActionsMenu(
                              actions: [
                                RuQiRowAction('查看团队', () => _showTeam(team)),
                                RuQiRowAction('团队设置', () => _editTeam(team)),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _matches(OperationsTeam team, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      team.id,
      team.name,
      team.customerName,
      team.owner,
      team.description,
    ].any((item) => item.toLowerCase().contains(value));
  }

  void _showTeam(OperationsTeam team) {
    showOperationsActionDialog(
      context,
      title: '团队详情',
      child: ListView(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        children: [
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountSectionTitle(
                  title: team.name,
                  description: '${team.id} · ${team.customerName}',
                ),
                const SizedBox(height: RuQiSpacing.md),
                const AccountInfoRow(
                  icon: Icons.workspace_premium_outlined,
                  title: '唯一所有者',
                  description: '每个团队仅允许一名所有者，拥有全部团队权限。',
                ),
                AccountInfoRow(
                  icon: Icons.groups_2_outlined,
                  title: '${team.memberCount} 名成员',
                  description: '成员可加入多个项目并按角色继承权限。',
                ),
                AccountInfoRow(
                  icon: Icons.apps_outlined,
                  title: '${team.appCount} 个订阅应用',
                  description: '${team.projectCount} 个项目由当前团队维护。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  team.description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context), height: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editTeam(OperationsTeam team) {
    showOperationsActionDialog(
      context,
      title: '团队设置',
      child: TeamSettingsBody(store: _store, initialTeamId: team.id),
    );
  }
}
