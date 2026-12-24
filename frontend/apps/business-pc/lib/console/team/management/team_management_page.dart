// 团队管理页面。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../../workspace_store.dart';
import '../models/team_models.dart';
import 'dialogs/invite_member_dialog.dart';
import 'tabs/api_keys_tab.dart';
import 'tabs/applications_tab.dart';
import 'tabs/approval_tab.dart';
import 'tabs/members_tab.dart';
import 'tabs/projects_tab.dart';
import 'tabs/roles_tab.dart';
import 'tabs/settings_tab.dart';
import 'team_management_sidebar.dart';

const teamManagementTabRouteIds = [
  'projects',
  'applications',
  'approval',
  'roles',
  'api-keys',
  'members',
  'settings',
];

int teamManagementTabIndex(String routeId) {
  final index = teamManagementTabRouteIds.indexOf(routeId);
  return index < 0 ? 0 : index;
}

String teamManagementTabRouteId(int index) {
  return teamManagementTabRouteIds[index.clamp(
    0,
    teamManagementTabRouteIds.length - 1,
  )];
}

class TeamManagementPage extends StatefulWidget {
  const TeamManagementPage({
    super.key,
    this.initialTab = 0,
    this.initialTeamIndex = 0,
    this.onTabSelected,
    this.onTeamSelected,
    this.consoleStore,
  });

  final int initialTab;
  final int initialTeamIndex;
  final ValueChanged<int>? onTabSelected;
  final ValueChanged<TeamItem>? onTeamSelected;
  final BusinessConsoleStore? consoleStore;

  @override
  State<TeamManagementPage> createState() => _TeamManagementPageState();
}

class _TeamManagementPageState extends State<TeamManagementPage> {
  late int _tab;
  late BusinessConsoleStore _store;
  late bool _ownsStore;
  String? _selectedTeamId;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _ownsStore = widget.consoleStore == null;
    _store = widget.consoleStore ?? BusinessConsoleStore();
    _selectInitialTeam();
  }

  @override
  void didUpdateWidget(covariant TeamManagementPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.consoleStore != widget.consoleStore) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.consoleStore == null;
      _store = widget.consoleStore ?? BusinessConsoleStore();
      _selectInitialTeam();
    }
  }

  @override
  void dispose() {
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  void _selectInitialTeam() {
    if (_store.teams.isEmpty) {
      _selectedTeamId = null;
      return;
    }
    final index = widget.initialTeamIndex.clamp(0, _store.teams.length - 1);
    _selectedTeamId = _store.teams[index].id;
    _store.ensureTeamWorkspace(_selectedTeamId!);
  }

  TeamItem? get _selectedTeam {
    if (_store.teams.isEmpty) return null;
    return _store.teams.firstWhere(
      (team) => team.id == _selectedTeamId,
      orElse: () => _store.teams.first,
    );
  }

  int _selectedTeamIndex(List<TeamItem> teams, TeamItem current) {
    final index = teams.indexWhere((team) => team.id == current.id);
    return index < 0 ? 0 : index;
  }

  void _selectTab(int value) {
    setState(() => _tab = value);
    widget.onTabSelected?.call(value);
  }

  void _selectTeam(int index) {
    if (index < 0 || index >= _store.teams.length) return;
    final team = _store.teams[index];
    setState(() => _selectedTeamId = team.id);
    _store.ensureTeamWorkspace(team.id);
    widget.onTeamSelected?.call(team);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final team = _selectedTeam;
        if (team == null) {
          return ColoredBox(
            color: theme.colorScheme.surface,
            child: const AccountEmptyState(
              icon: Icons.groups_outlined,
              title: '暂无可管理团队',
              description: '请先新建团队，再配置项目、成员和角色权限。',
            ),
          );
        }
        _store.ensureTeamWorkspace(team.id);
        final selectedIndex = _selectedTeamIndex(_store.teams, team);
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TeamManagementSidebar(
              selected: _tab,
              teams: _store.teams,
              selectedTeamIndex: selectedIndex,
              onTeamSelected: _selectTeam,
              onSelected: _selectTab,
              onCloneMembers: () => _showCloneMembers(context, team),
              onCleanInvites: () => showAccountToast(context, '已清理当前团队的过期邀请链接'),
              onTransfer: () => _showTransferTeam(context, team),
              onDissolve: () => _confirmDissolve(context, team),
            ),
            Expanded(
              child: ColoredBox(
                color: theme.colorScheme.surface,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AccountPageHeader(
                        title: _tabTitle,
                        description: _tabDescription,
                        actions: _pageActions(context, team),
                      ),
                      const SizedBox(height: RuQiSpacing.lg),
                      AnimatedSwitcher(
                        duration: RuQiMotion.resolve(
                          context,
                          RuQiMotion.normal,
                        ),
                        switchInCurve: RuQiMotion.easeOut,
                        layoutBuilder: (currentChild, previousChildren) =>
                            Stack(
                              fit: StackFit.passthrough,
                              alignment: Alignment.topLeft,
                              children: [...previousChildren, ?currentChild],
                            ),
                        child: KeyedSubtree(
                          key: ValueKey('$_tab-${team.id}'),
                          child: _tabContent(context, team),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  String get _tabTitle => switch (_tab) {
    0 => '团队项目',
    1 => '团队申请',
    2 => '审批管理',
    3 => '角色权限',
    4 => 'API 密钥',
    5 => '成员管理',
    6 => '团队设置',
    _ => '团队项目',
  };

  String get _tabDescription => switch (_tab) {
    0 => '团队下面的所有项目展示在这里。',
    1 => '查看并管理成员提交的团队加入申请。',
    2 => '处理需要团队管理员确认的业务申请。',
    3 => '通过角色组控制成员对团队资源的访问范围。',
    4 => '管理团队服务端接口和第三方集成的访问密钥。',
    5 => '邀请成员、分配角色、调整参与项目和管理团队密钥。',
    6 => '维护团队名称、基础信息和安全设置。',
    _ => '团队下面的所有项目展示在这里。',
  };

  List<Widget> _pageActions(BuildContext context, TeamItem team) {
    if (_tab == 0) {
      return [
        AccountPrimaryButton(
          label: '新项目',
          icon: Icons.add_rounded,
          onPressed: () => _createProject(context, team),
        ),
      ];
    }
    return const [];
  }

  Widget _tabContent(BuildContext context, TeamItem team) {
    return switch (_tab) {
      0 => ProjectsTab(
        projects: List.of(_store.projectsFor(team.id)),
        onCreate: () => _createProject(context, team),
        onOpenProject: (project, action) =>
            _openProject(context, team, project, action),
      ),
      1 => TeamApplicationsTab(
        applications: _store.applicationsFor(team.id),
        onApprove: (record) => _resolveApplication(context, team, record, true),
        onReject: (record) => _resolveApplication(context, team, record, false),
      ),
      2 => ApprovalTab(
        approvals: _store.approvalsFor(team.id),
        onApprove: (record) => _handleApproval(context, team, record, true),
        onReject: (record) => _handleApproval(context, team, record, false),
      ),
      3 => RolesTab(
        roles: _store.rolesFor(team.id),
        onCreate: () => _createRole(context, team),
        onEdit: (role) => _editRole(context, team, role),
        onDelete: (role) => _deleteRole(context, team, role),
        onSave: () => showAccountToast(context, '角色权限已保存'),
      ),
      4 => const TeamApiKeysTab(),
      5 => MembersTab(
        members: _store.membersFor(team.id),
        onInvite: () => _inviteMember(context, team),
        onEdit: (member) => _editMember(context, team, member),
        onRemove: (member) => _removeMember(context, team, member),
        onRotateKey: () => _rotateTeamKey(context),
        onJoinRequest: () => _showJoinRequest(context, team),
        onEditProjects: (member) => _editMemberProjects(context, team, member),
      ),
      6 => TeamSettingsTab(
        key: ValueKey('team-settings-${team.id}'),
        team: team,
        initialDescription: _store.teamDescriptionFor(team.id),
        onSave: (name, description) =>
            _saveTeamSettings(context, team, name, description),
      ),
      _ => const SizedBox.shrink(),
    };
  }

  Future<void> _createProject(BuildContext context, TeamItem team) async {
    final name = await _showTextForm(
      context,
      title: '新建项目',
      label: '项目名称',
      hint: '例如：TospinoMall · 加纳',
      confirmLabel: '创建项目',
    );
    if (name == null || !mounted || !context.mounted) return;
    _store.createTeamProject(team.id, name: name);
    showAccountToast(context, '项目 $name 已创建');
  }

  void _openProject(
    BuildContext context,
    TeamItem team,
    BusinessTeamProjectRecord project,
    String action,
  ) {
    if (action == '角色权限') {
      _selectTab(3);
      return;
    }
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${project.name} · $action'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountInfoRow(
                icon: Icons.storefront_outlined,
                title: project.platform,
                description: '${project.region} · ${project.status}',
              ),
              AccountInfoRow(
                icon: Icons.business_outlined,
                title: project.merchant,
                description: project.owner,
              ),
              AccountInfoRow(
                icon: Icons.groups_outlined,
                title: project.members,
                description: '所属团队：${team.name}',
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Text(
                '当前原型会保留项目与成员状态；点击下方按钮模拟进入对应端。',
                style: Theme.of(dialogContext).textTheme.bodySmall
                    ?.copyWith(color: accountMuted(dialogContext)),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
          AccountPrimaryButton(
            label: '打开$action',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              showAccountToast(
                context,
                '已打开 ${team.name} · ${project.name} · $action',
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _resolveApplication(
    BuildContext context,
    TeamItem team,
    BusinessTeamApplicationRecord record,
    bool approve,
  ) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: approve ? '同意团队申请' : '拒绝团队申请',
      message: approve
          ? '同意后，${record.applicant} 将加入 ${team.name} 并继承“普通成员”角色。'
          : '拒绝后，申请记录会保留并标记为已拒绝。',
      confirmLabel: approve ? '同意' : '拒绝',
      danger: !approve,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    _store.resolveTeamApplication(team.id, record.id, approved: approve);
    showAccountToast(context, approve ? '已同意团队申请' : '已拒绝团队申请');
  }

  Future<void> _handleApproval(
    BuildContext context,
    TeamItem team,
    BusinessTeamApprovalRecord record,
    bool approve,
  ) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: approve ? '同意申请' : '拒绝申请',
      message: approve
          ? '同意后，${record.applicant} 将加入 ${team.name} 并继承“普通成员”角色。'
          : '拒绝后，申请记录将保留，申请人可以重新提交。',
      confirmLabel: approve ? '同意' : '拒绝',
      danger: !approve,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    _store.resolveTeamApproval(team.id, record.id, approved: approve);
    showAccountToast(context, approve ? '已同意加入申请' : '已拒绝加入申请');
  }

  Future<void> _createRole(BuildContext context, TeamItem team) async {
    final name = await _showTextForm(
      context,
      title: '创建角色',
      label: '角色名称',
      hint: '例如：项目管理员',
      confirmLabel: '创建角色',
    );
    if (name == null || !mounted || !context.mounted) return;
    _store.createTeamRole(team.id, name: name);
    showAccountToast(context, '角色 $name 已创建');
  }

  Future<void> _editRole(
    BuildContext context,
    TeamItem team,
    TeamRole role,
  ) async {
    final name = await _showTextForm(
      context,
      title: '编辑角色',
      label: '角色名称',
      hint: role.name,
      initialValue: role.name,
      confirmLabel: '保存',
    );
    if (name == null || !mounted || !context.mounted) return;
    _store.updateTeamRole(team.id, role.name, name: name);
    showAccountToast(context, '角色名称已更新');
  }

  Future<void> _deleteRole(
    BuildContext context,
    TeamItem team,
    TeamRole role,
  ) async {
    if (role.name == '所有者' || role.name == '管理员') {
      showAccountToast(context, '${role.name} 为系统角色，不能删除');
      return;
    }
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '删除角色组',
      message: '删除 ${role.name} 后，使用该角色的成员将失去对应权限。此操作不可撤销。',
      confirmLabel: '删除',
      danger: true,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    _store.deleteTeamRole(team.id, role.name);
    showAccountToast(context, '角色组已删除');
  }

  Future<void> _inviteMember(BuildContext context, TeamItem team) async {
    final result = await showDialog<InviteMemberValue>(
      context: context,
      builder: (_) => const InviteMemberDialog(),
    );
    if (result == null || !mounted || !context.mounted) return;
    _store.addTeamMember(
      team.id,
      TeamMember(
        name: result.email.split('@').first,
        email: result.email,
        role: result.role,
        status: '等待接受',
        projectCount: 0,
      ),
    );
    showAccountToast(context, '邀请已发送至 ${result.email}');
  }

  Future<void> _editMember(
    BuildContext context,
    TeamItem team,
    TeamMember member,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('编辑 ${member.name}'),
        content: SizedBox(
          width: 420,
          child: DropdownButtonFormField<String>(
            initialValue: member.role,
            decoration: const InputDecoration(labelText: '团队角色'),
            items: const [
              DropdownMenuItem(value: '管理员', child: Text('管理员')),
              DropdownMenuItem(value: '项目管理员', child: Text('项目管理员')),
              DropdownMenuItem(value: '普通成员', child: Text('普通成员')),
              DropdownMenuItem(value: '访客', child: Text('访客')),
            ],
            onChanged: (value) =>
                Navigator.of(dialogContext).pop(value ?? member.role),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
        ],
      ),
    );
    if (result == null || !mounted || !context.mounted) return;
    _store.updateTeamMember(team.id, member.email, role: result);
    showAccountToast(context, '${member.name} 的角色已更新为 $result');
  }

  Future<void> _removeMember(
    BuildContext context,
    TeamItem team,
    TeamMember member,
  ) async {
    if (member.role == '所有者') {
      showAccountToast(context, '团队所有者不能被移除');
      return;
    }
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '移除成员',
      message: '确定将 ${member.name} 从 ${team.name} 移除吗？',
      confirmLabel: '移除',
      danger: true,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    _store.removeTeamMember(team.id, member.email);
    showAccountToast(context, '已移除 ${member.name}');
  }

  void _editMemberProjects(
    BuildContext context,
    TeamItem team,
    TeamMember member,
  ) {
    final projects = _store.projectsFor(team.id);
    final selected = <String>{
      for (final (index, project) in projects.indexed)
        if (index < member.projectCount) project.id,
    };
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('设置 ${member.name} 的参与项目'),
          content: SizedBox(
            width: 520,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 420),
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final project in projects)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(project.name),
                      subtitle: Text(project.platform),
                      value: selected.contains(project.id),
                      onChanged: (checked) {
                        setDialogState(() {
                          if (checked == true) {
                            selected.add(project.id);
                          } else {
                            selected.remove(project.id);
                          }
                        });
                      },
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            AccountPrimaryButton(
              label: '保存项目',
              onPressed: () {
                Navigator.of(dialogContext).pop();
                _store.updateTeamMember(
                  team.id,
                  member.email,
                  projectCount: selected.length,
                );
                showAccountToast(
                  context,
                  '${member.name} 已参与 ${selected.length} 个项目',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _saveTeamSettings(
    BuildContext context,
    TeamItem team,
    String name,
    String description,
  ) {
    _store.updateTeam(team.id, name: name, description: description);
    showAccountToast(context, '团队设置已保存');
  }

  Future<void> _rotateTeamKey(BuildContext context) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '轮换团队密钥',
      message: '轮换后旧密钥立即失效。请同步更新所有依赖该密钥的集成。',
      confirmLabel: '轮换密钥',
      danger: true,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('新团队密钥'),
        content: const SelectableText(
          'team_sk_5f8b3d2a7c0e4b1f9d84a6c2e3107f62',
          style: RuQiTextStyles.mono,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('已复制'),
          ),
        ],
      ),
    );
  }

  void _showJoinRequest(BuildContext context, TeamItem team) {
    var teamKey = '';
    var note = '';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('申请加入团队'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RuQiTextField(
                label: '团队 ID 或邀请链接',
                hintText: '粘贴团队 ID / 邀请链接',
                onChanged: (value) => teamKey = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(
                label: '申请说明',
                hintText: '简要说明你的身份和申请原因',
                maxLines: 3,
                onChanged: (value) => note = value,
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
            label: '提交申请',
            onPressed: () {
              if (teamKey.trim().isEmpty || note.trim().isEmpty) {
                showAccountToast(dialogContext, '请填写团队标识和申请说明');
                return;
              }
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '申请已提交，等待目标团队管理员审核');
            },
          ),
        ],
      ),
    );
  }

  void _showCloneMembers(BuildContext context, TeamItem team) {
    final targets = _store.teams
        .where((item) => item.id != team.id)
        .toList(growable: false);
    if (targets.isEmpty) {
      showAccountToast(context, '没有可克隆到的其它团队');
      return;
    }
    var targetId = targets.first.id;
    var syncRoles = true;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('克隆成员 · ${team.name}'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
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
                CheckboxListTile(
                  value: syncRoles,
                  onChanged: (value) =>
                      setDialogState(() => syncRoles = value ?? false),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('同步成员角色'),
                  subtitle: const Text('目标团队中已有的成员不会重复添加'),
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
                final target = targets.firstWhere(
                  (item) => item.id == targetId,
                );
                final existing = _store
                    .membersFor(target.id)
                    .map((member) => member.email)
                    .toSet();
                var added = 0;
                for (final member in _store.membersFor(team.id)) {
                  if (existing.contains(member.email)) continue;
                  _store.addTeamMember(
                    target.id,
                    TeamMember(
                      name: member.name,
                      email: member.email,
                      role: syncRoles ? member.role : '普通成员',
                      status: '等待接受',
                      projectCount: 0,
                    ),
                  );
                  added++;
                }
                Navigator.of(dialogContext).pop();
                showAccountToast(
                  context,
                  added == 0 ? '目标团队已包含全部成员' : '已克隆 $added 名成员到 ${target.name}',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showTransferTeam(BuildContext context, TeamItem team) {
    var email = '';
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('移交 ${team.name}'),
        content: SizedBox(
          width: 440,
          child: RuQiTextField(
            label: '接收人邮箱',
            isRequired: true,
            hintText: 'owner@example.com',
            onChanged: (value) => email = value,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '发送移交确认',
            onPressed: () {
              final target = email.trim();
              if (!target.contains('@')) {
                showAccountToast(dialogContext, '请输入有效邮箱');
                return;
              }
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '团队移交确认已发送至 $target');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDissolve(BuildContext context, TeamItem team) async {
    if (_store.teams.length <= 1) {
      showAccountToast(context, '至少需要保留一个团队');
      return;
    }
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '解散团队',
      message: '解散 ${team.name} 后，团队项目、成员和角色权限将无法恢复。',
      confirmLabel: '解散团队',
      danger: true,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    _store.leaveTeam(team.id);
    final next = _store.teams.first;
    setState(() => _selectedTeamId = next.id);
    _store.ensureTeamWorkspace(next.id);
    showAccountToast(context, '团队 ${team.name} 已解散');
    widget.onTeamSelected?.call(next);
  }

  Future<String?> _showTextForm(
    BuildContext context, {
    required String title,
    required String label,
    required String hint,
    required String confirmLabel,
    String initialValue = '',
  }) {
    var value = initialValue;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: TextFormField(
            autofocus: true,
            initialValue: initialValue,
            decoration: InputDecoration(labelText: label, hintText: hint),
            onChanged: (next) => value = next,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: confirmLabel,
            onPressed: () {
              final next = value.trim();
              if (next.isEmpty) {
                showAccountToast(dialogContext, '$label不能为空');
                return;
              }
              Navigator.of(dialogContext).pop(next);
            },
          ),
        ],
      ),
    );
  }
}
