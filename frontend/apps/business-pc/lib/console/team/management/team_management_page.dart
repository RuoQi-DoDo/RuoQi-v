// 团队管理页面。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../data/team_fixtures.dart';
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
  });

  final int initialTab;
  final int initialTeamIndex;
  final ValueChanged<int>? onTabSelected;
  final ValueChanged<TeamItem>? onTeamSelected;

  @override
  State<TeamManagementPage> createState() => _TeamManagementPageState();
}

class _TeamManagementPageState extends State<TeamManagementPage> {
  late int _tab;
  late int _selectedTeamIndex;
  late final List<TeamMember> _members = List.of(initialMembers);
  late final List<TeamRole> _roles = List.of(initialRoles);

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _selectedTeamIndex = widget.initialTeamIndex;
  }

  void _selectTab(int value) {
    setState(() => _tab = value);
    widget.onTabSelected?.call(value);
  }

  void _selectTeam(int index) {
    setState(() => _selectedTeamIndex = index);
    widget.onTeamSelected?.call(initialTeams[index]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeamManagementSidebar(
          selected: _tab,
          teams: initialTeams,
          selectedTeamIndex: _selectedTeamIndex,
          onTeamSelected: _selectTeam,
          onSelected: _selectTab,
          onCloneMembers: () => _showCloneMembers(context),
          onCleanInvites: () => showAccountToast(context, '已清理 3 个过期邀请链接'),
          onTransfer: () => _showTransferTeam(context),
          onDissolve: () => _confirmDissolve(context),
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
                    actions: _pageActions(context),
                  ),
                  const SizedBox(height: RuQiSpacing.lg),
                  AnimatedSwitcher(
                    duration: RuQiMotion.resolve(context, RuQiMotion.normal),
                    switchInCurve: RuQiMotion.easeOut,
                    layoutBuilder: (currentChild, previousChildren) => Stack(
                      fit: StackFit.passthrough,
                      alignment: Alignment.topLeft,
                      children: [...previousChildren, ?currentChild],
                    ),
                    child: KeyedSubtree(
                      key: ValueKey(_tab),
                      child: _tabContent(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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

  List<Widget> _pageActions(BuildContext context) {
    if (_tab == 0) {
      return [
        AccountPrimaryButton(
          label: '新项目',
          icon: Icons.add_rounded,
          onPressed: () => _createProject(context),
        ),
      ];
    }
    return const [];
  }

  Widget _tabContent(BuildContext context) {
    return switch (_tab) {
      0 => ProjectsTab(onCreate: () => _createProject(context)),
      1 => const TeamApplicationsTab(),
      2 => ApprovalTab(
        onApprove: () => _handleApproval(context, true),
        onReject: () => _handleApproval(context, false),
      ),
      3 => RolesTab(
        roles: _roles,
        onCreate: () => _createRole(context),
        onEdit: () => _editRole(context),
        onDelete: () => _deleteRole(context),
        onSave: () => showAccountToast(context, '角色权限已保存'),
      ),
      4 => const TeamApiKeysTab(),
      5 => MembersTab(
        members: _members,
        onInvite: () => _inviteMember(context),
        onEdit: (member) => _editMember(context, member),
        onRemove: (member) => _removeMember(context, member),
        onRotateKey: () => _rotateTeamKey(context),
        onJoinRequest: () => _showJoinRequest(context),
      ),
      6 => const TeamSettingsTab(),
      _ => const SizedBox.shrink(),
    };
  }

  Future<void> _createProject(BuildContext context) async {
    final name = await _showTextForm(
      context,
      title: '新建项目',
      label: '项目名称',
      hint: '例如：TospinoMall · 加纳',
      confirmLabel: '创建项目',
    );
    if (name != null && context.mounted) {
      showAccountToast(context, '项目 $name 已创建');
    }
  }

  Future<void> _handleApproval(BuildContext context, bool approve) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: approve ? '同意申请' : '拒绝申请',
      message: approve ? '同意后，该账号将加入团队并继承“普通成员”角色。' : '拒绝后，申请记录将保留，申请人可以重新提交。',
      confirmLabel: approve ? '同意' : '拒绝',
      danger: !approve,
    );
    if (confirmed && context.mounted) {
      showAccountToast(context, approve ? '已同意加入申请' : '已拒绝加入申请');
    }
  }

  Future<void> _createRole(BuildContext context) async {
    final name = await _showTextForm(
      context,
      title: '创建角色',
      label: '角色名称',
      hint: '例如：项目管理员',
      confirmLabel: '创建角色',
    );
    if (name != null && context.mounted) {
      _roles.insert(0, TeamRole(name, 0, '自定义角色'));
      setState(() {});
      showAccountToast(context, '角色 $name 已创建');
    }
  }

  Future<void> _editRole(BuildContext context) async {
    final name = await _showTextForm(
      context,
      title: '编辑角色',
      label: '角色名称',
      hint: '项目管理员',
      confirmLabel: '保存',
    );
    if (name != null && context.mounted) showAccountToast(context, '角色名称已更新');
  }

  Future<void> _deleteRole(BuildContext context) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '删除角色组',
      message: '删除后，使用该角色的成员将失去对应权限。此操作不可撤销。',
      confirmLabel: '删除',
      danger: true,
    );
    if (confirmed && context.mounted) showAccountToast(context, '角色组已删除');
  }

  Future<void> _inviteMember(BuildContext context) async {
    final result = await showDialog<InviteMemberValue>(
      context: context,
      builder: (_) => const InviteMemberDialog(),
    );
    if (result == null || !mounted || !context.mounted) return;
    setState(() {
      _members.insert(
        0,
        TeamMember(
          name: result.email.split('@').first,
          email: result.email,
          role: result.role,
          status: '等待接受',
          projectCount: 0,
        ),
      );
    });
    showAccountToast(context, '邀请已发送至 ${result.email}');
  }

  Future<void> _editMember(BuildContext context, TeamMember member) async {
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
    if (result != null && context.mounted) {
      showAccountToast(context, '${member.name} 的角色已更新为 $result');
    }
  }

  Future<void> _removeMember(BuildContext context, TeamMember member) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '移除成员',
      message: '确定将 ${member.name} 从团队移除吗？',
      confirmLabel: '移除',
      danger: true,
    );
    if (confirmed && context.mounted) {
      setState(() => _members.remove(member));
      showAccountToast(context, '已移除 ${member.name}');
    }
  }

  Future<void> _rotateTeamKey(BuildContext context) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '轮换团队密钥',
      message: '轮换后旧密钥立即失效。请同步更新所有依赖该密钥的集成。',
      confirmLabel: '轮换密钥',
      danger: true,
    );
    if (confirmed && context.mounted) {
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
  }

  void _showJoinRequest(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('申请加入团队'),
        content: const SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: '团队 ID 或邀请链接',
                  hintText: '粘贴团队 ID / 邀请链接',
                ),
              ),
              SizedBox(height: RuQiSpacing.md),
              TextField(
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: '申请说明',
                  hintText: '简要说明你的身份和申请原因',
                ),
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
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '申请已提交，等待团队管理员审核');
            },
          ),
        ],
      ),
    );
  }

  void _showCloneMembers(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('克隆成员到其它团队'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: '苏州团队',
                decoration: const InputDecoration(labelText: '目标团队'),
                items: const [
                  DropdownMenuItem(value: '苏州团队', child: Text('苏州团队')),
                  DropdownMenuItem(value: '柳州团队', child: Text('柳州团队')),
                ],
                onChanged: null,
              ),
              const SizedBox(height: RuQiSpacing.md),
              const CheckboxListTile(
                value: true,
                onChanged: null,
                contentPadding: EdgeInsets.zero,
                title: Text('同步成员角色'),
                subtitle: Text('目标团队已存在的成员不会被重复添加'),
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
              showAccountToast(context, '成员已克隆到目标团队');
            },
          ),
        ],
      ),
    );
  }

  void _showTransferTeam(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('移交团队'),
        content: const SizedBox(
          width: 440,
          child: TextField(
            decoration: InputDecoration(
              labelText: '接收人邮箱',
              hintText: 'owner@example.com',
            ),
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
              Navigator.of(dialogContext).pop();
              showAccountToast(context, '团队移交确认已发送');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDissolve(BuildContext context) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '解散团队',
      message: '解散后团队应用、成员关系和项目关联将无法恢复。请输入团队名称确认。',
      confirmLabel: '解散团队',
      danger: true,
    );
    if (confirmed && context.mounted) showAccountToast(context, '团队解散申请已提交');
  }

  Future<String?> _showTextForm(
    BuildContext context, {
    required String title,
    required String label,
    required String hint,
    required String confirmLabel,
  }) {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: TextField(
            controller: controller,
            autofocus: true,
            decoration: InputDecoration(labelText: label, hintText: hint),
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
              final value = controller.text.trim();
              if (value.isEmpty) {
                showAccountToast(dialogContext, '$label不能为空');
                return;
              }
              Navigator.of(dialogContext).pop(value);
            },
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}
