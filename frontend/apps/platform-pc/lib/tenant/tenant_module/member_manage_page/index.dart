import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// 成员管理（运营后台）——查看、邀请和调整客户空间成员。
class MemberManagePage extends StatelessWidget {
  const MemberManagePage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('成员管理')),
      body: MemberManageBody(store: store),
    );
  }
}

/// 成员管理正文（供运营后台对话框右侧内容区内嵌展示）。
class MemberManageBody extends StatefulWidget {
  const MemberManageBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<MemberManageBody> createState() => _MemberManageBodyState();
}

class _MemberManageBodyState extends State<MemberManageBody> {
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String _query = '';
  String _status = '全部';

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
  }

  @override
  void didUpdateWidget(covariant MemberManageBody oldWidget) {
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
        final records = _store.members
            .where(
              (member) =>
                  (_status == '全部' || member.status == _status) &&
                  _matches(member, _query),
            )
            .toList(growable: false);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '成员管理',
                description: '查看客户空间成员、所属团队、角色与登录状态。',
                actions: [
                  AccountPrimaryButton(
                    label: '邀请成员',
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: _inviteMember,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '成员总数',
                    value: '${_store.members.length}',
                    note: '跨客户空间的成员账号',
                  ),
                  ReviewMetricCard(
                    label: '活跃成员',
                    value:
                        '${_store.members.where((item) => item.status == '活跃').length}',
                    note: '近 30 天正常登录',
                    highlight: true,
                  ),
                  ReviewMetricCard(
                    label: '停用 / 待接受',
                    value:
                        '${_store.members.where((item) => item.status != '活跃').length}',
                    note: '需要关注或重新邀请',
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
                            title: '空间成员',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${_store.members.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RuQiSearchField(
                                  key: const ValueKey('member-manage-search'),
                                  hintText: '搜索姓名、邮箱、客户或团队',
                                  controller: _searchController,
                                  onChanged: (value) =>
                                      setState(() => _query = value.trim()),
                                ),
                              ),
                              const SizedBox(width: RuQiSpacing.md),
                              OutlinedButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _status = '全部';
                                  });
                                },
                                child: const Text('重置'),
                              ),
                            ],
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const [
                                '全部',
                                '活跃',
                                '待接受',
                                '已停用',
                              ])
                                ChoiceChip(
                                  key: ValueKey('member-status-$status'),
                                  label: Text(status),
                                  selected: _status == status,
                                  onSelected: (_) =>
                                      setState(() => _status = status),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.person_search_outlined,
                        title: '没有符合条件的成员',
                        description: '调整搜索关键词或成员状态后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [20, 25, 18, 15, 12, 10],
                        labels: ['成员', '邮箱', '所属客户', '角色', '状态', '操作'],
                      ),
                      for (final (index, member) in records.indexed)
                        AccountTableRow(
                          key: ValueKey('member-row-${member.id}'),
                          flex: const [20, 25, 18, 15, 12, 10],
                          showDivider: index != records.length - 1,
                          cells: [
                            Row(
                              children: [
                                AccountAvatar(label: member.name, size: 28),
                                const SizedBox(width: RuQiSpacing.xs),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        member.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        member.teamName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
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
                              member.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              member.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(member.role),
                            AccountStatusDot(
                              label: member.status,
                              color: _statusColor(member.status),
                              filled: true,
                            ),
                            RuQiRowActionsMenu(
                              semanticsLabel: '成员操作',
                              actions: [
                                RuQiRowAction('编辑角色', () => _editRole(member)),
                                RuQiRowAction(
                                  member.status == '已停用' ? '重新启用' : '停用成员',
                                  () => _toggleStatus(member),
                                ),
                                RuQiRowAction(
                                  '移除成员',
                                  () => _removeMember(member),
                                ),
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

  bool _matches(OperationsMember member, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      member.id,
      member.name,
      member.email,
      member.role,
      member.status,
      member.customerName,
      member.teamName,
    ].any((item) => item.toLowerCase().contains(value));
  }

  Color _statusColor(String status) {
    return switch (status) {
      '活跃' => accountGreen,
      '待接受' => Theme.of(context).colorScheme.primary,
      _ => accountOrange,
    };
  }

  Future<void> _inviteMember() async {
    var name = '';
    var email = '';
    String role = '成员';
    String customerName = _store.customers.first.name;
    String teamName = _store.teams
        .where((item) => item.customerName == customerName)
        .first
        .name;
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          final teams = _store.teams
              .where((item) => item.customerName == customerName)
              .toList(growable: false);
          if (teams.isNotEmpty && !teams.any((item) => item.name == teamName)) {
            teamName = teams.first.name;
          }
          return AlertDialog(
            title: const Text('邀请成员'),
            content: SizedBox(
              width: 480,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RuQiTextField(
                    key: const ValueKey('invite-member-name'),
                    label: '成员姓名',
                    isRequired: true,
                    hintText: '例如：周宁',
                    onChanged: (value) => name = value,
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  RuQiTextField(
                    key: const ValueKey('invite-member-email'),
                    label: '邮箱',
                    isRequired: true,
                    hintText: 'name@example.com',
                    onChanged: (value) => email = value,
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  RuQiSelectField<String>(
                    value: customerName,
                    label: '所属客户',
                    options: [
                      for (final customer in _store.customers)
                        RuQiSelectOption(
                          value: customer.name,
                          label: customer.name,
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setDialogState(() {
                        customerName = value;
                        teamName = _store.teams
                            .where((item) => item.customerName == value)
                            .first
                            .name;
                      });
                    },
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  RuQiSelectField<String>(
                    value: teamName,
                    label: '所属团队',
                    options: [
                      for (final team in teams)
                        RuQiSelectOption(value: team.name, label: team.name),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() => teamName = value);
                      }
                    },
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  RuQiSelectField<String>(
                    value: role,
                    label: '成员角色',
                    options: const [
                      RuQiSelectOption(value: '管理员', label: '管理员'),
                      RuQiSelectOption(value: '成员', label: '成员'),
                      RuQiSelectOption(value: '访客', label: '访客'),
                    ],
                    onChanged: (value) {
                      if (value != null) setDialogState(() => role = value);
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('取消'),
              ),
              FilledButton(
                onPressed: () {
                  if (name.trim().isEmpty || !email.contains('@')) {
                    showAccountToast(dialogContext, '请填写成员姓名和有效邮箱');
                    return;
                  }
                  Navigator.of(dialogContext).pop(true);
                },
                child: const Text('发送邀请'),
              ),
            ],
          );
        },
      ),
    );
    if (created == true && mounted) {
      _store.inviteMember(
        name: name,
        email: email,
        role: role,
        customerName: customerName,
        teamName: teamName,
      );
      showAccountToast(context, '邀请已发送至 ${email.trim()}');
    }
  }

  Future<void> _editRole(OperationsMember member) async {
    var role = member.role;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('编辑 ${member.name} 的角色'),
          content: SizedBox(
            width: 420,
            child: RuQiSelectField<String>(
              value: role,
              label: '成员角色',
              options: const [
                RuQiSelectOption(value: '管理员', label: '管理员'),
                RuQiSelectOption(value: '成员', label: '成员'),
                RuQiSelectOption(value: '访客', label: '访客'),
              ],
              onChanged: (value) {
                if (value != null) setDialogState(() => role = value);
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(role),
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
    if (result == null || !mounted) return;
    _store.updateMemberRole(member.id, result);
    showAccountToast(context, '${member.name} 的角色已更新为 $result');
  }

  Future<void> _toggleStatus(OperationsMember member) async {
    final disabling = member.status != '已停用';
    final confirmed = await showAccountConfirmDialog(
      context,
      title: disabling ? '停用成员' : '重新启用成员',
      message: disabling ? '停用后该成员无法登录对应客户空间，已有数据不会删除。' : '重新启用后，该成员可以恢复登录。',
      confirmLabel: disabling ? '停用' : '启用',
      danger: disabling,
    );
    if (!confirmed || !mounted) return;
    _store.toggleMemberStatus(member.id);
    showAccountToast(context, disabling ? '成员已停用' : '成员已重新启用');
  }

  Future<void> _removeMember(OperationsMember member) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '移除成员',
      message: '确定将 ${member.name} 从 ${member.teamName} 移除吗？',
      confirmLabel: '移除',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    _store.removeMember(member.id);
    showAccountToast(context, '已移除 ${member.name}');
  }
}
