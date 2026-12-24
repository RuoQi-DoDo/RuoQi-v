// 角色列表、权限矩阵与数据权限。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../models/team_models.dart';

class RolesTab extends StatefulWidget {
  const RolesTab({
    super.key,
    required this.roles,
    required this.onCreate,
    required this.onEdit,
    required this.onDelete,
    required this.onSave,
  });

  final List<TeamRole> roles;
  final VoidCallback onCreate;
  final ValueChanged<TeamRole> onEdit;
  final ValueChanged<TeamRole> onDelete;
  final VoidCallback onSave;

  @override
  State<RolesTab> createState() => RolesTabState();
}

class RolesTabState extends State<RolesTab> {
  int _mode = 0;
  String? _selectedRoleName;

  TeamRole get _selectedRole {
    return widget.roles.firstWhere(
      (role) => role.name == _selectedRoleName,
      orElse: () => widget.roles.isEmpty
          ? const TeamRole('项目管理员', 0, '管理指定项目')
          : widget.roles.first,
    );
  }

  @override
  void didUpdateWidget(covariant RolesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedRoleName == null ||
        !widget.roles.any((role) => role.name == _selectedRoleName)) {
      _selectedRoleName = widget.roles.isEmpty ? null : widget.roles.first.name;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedRole;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: RuQiSpacing.xs,
                runSpacing: RuQiSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ChoiceChip(
                    label: const Text('角色列表'),
                    selected: _mode == 0,
                    onSelected: (_) => setState(() => _mode = 0),
                  ),
                  ChoiceChip(
                    label: const Text('权限矩阵'),
                    selected: _mode == 1,
                    onSelected: (_) => setState(() => _mode = 1),
                  ),
                  ChoiceChip(
                    label: const Text('数据权限'),
                    selected: _mode == 2,
                    onSelected: (_) => setState(() => _mode = 2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            if (_mode == 0)
              AccountPrimaryButton(label: '创建角色', onPressed: widget.onCreate)
            else
              AccountPrimaryButton(label: '保存权限', onPressed: widget.onSave),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        if (_mode == 0) _roleList(context),
        if (_mode == 1)
          _PermissionMatrix(
            key: ValueKey('permission-${selected.name}'),
            role: selected,
          ),
        if (_mode == 2)
          _DataPermissionCard(
            key: ValueKey('data-permission-${selected.name}'),
            role: selected,
          ),
      ],
    );
  }

  Widget _roleList(BuildContext context) {
    if (widget.roles.isEmpty) {
      return const AccountPanel(
        padding: EdgeInsets.zero,
        child: AccountEmptyState(
          icon: Icons.admin_panel_settings_outlined,
          title: '暂无角色',
          description: '创建角色后可以为不同成员分配功能与数据权限。',
        ),
      );
    }
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AccountTableHeader(
            flex: [24, 16, 14, 28, 18],
            labels: ['角色名称', '标识', '成员', '说明', '操作'],
          ),
          for (final (index, role) in widget.roles.indexed)
            Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: () => setState(() => _selectedRoleName = role.name),
                child: AccountTableRow(
                  flex: const [24, 16, 14, 28, 18],
                  selected: role.name == _selectedRole.name,
                  showDivider: index != widget.roles.length - 1,
                  cells: [
                    Row(
                      children: [
                        AccountAvatar(label: role.name, size: 28),
                        const SizedBox(width: RuQiSpacing.sm),
                        Text(
                          role.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Text(role.code),
                    Text('${role.members} 人'),
                    Text(
                      role.description,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    PopupMenuButton<String>(
                      tooltip: '角色操作',
                      icon: const Icon(Icons.more_horiz_rounded, size: 18),
                      onSelected: (value) {
                        setState(() => _selectedRoleName = role.name);
                        if (value == 'edit') widget.onEdit(role);
                        if (value == 'delete') widget.onDelete(role);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('编辑角色')),
                        PopupMenuItem(value: 'delete', child: Text('删除角色组')),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PermissionMatrix extends StatefulWidget {
  const _PermissionMatrix({super.key, required this.role});

  final TeamRole role;

  @override
  State<_PermissionMatrix> createState() => _PermissionMatrixState();
}

class _PermissionMatrixState extends State<_PermissionMatrix> {
  final _checked = <String>{'团队查看', '应用查看', '项目查看', '项目配置'};

  @override
  Widget build(BuildContext context) {
    final isOwner = widget.role.name == '所有者';
    final isAdmin = isOwner || widget.role.name == '管理员';
    const modules = {
      '团队': ['团队查看', '成员管理', '角色管理'],
      '应用': ['应用查看', '应用配置', '密钥管理'],
      '项目': ['项目查看', '项目配置', '数据导出'],
      '审计': ['日志查看', '日志导出'],
    };
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountSectionTitle(
            title: widget.role.name,
            description: isOwner
                ? '所有者默认拥有团队全部权限，不能取消核心管理能力。'
                : '勾选该角色可以访问的功能。管理员与所有用户为系统默认角色。',
            trailing: AccountStatusDot(
              label: isOwner ? '全部权限' : '${widget.role.members} 名成员',
              color: isOwner ? context.accountPrimary : accountGreen,
              filled: true,
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          for (final module in modules.entries) ...[
            Text(
              module.key,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Wrap(
              children: [
                for (final permission in module.value)
                  SizedBox(
                    width: 160,
                    child: CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(
                        permission,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      value:
                          isOwner || isAdmin || _checked.contains(permission),
                      onChanged: isOwner
                          ? null
                          : (value) {
                              setState(() {
                                if (value == true) {
                                  _checked.add(permission);
                                } else {
                                  _checked.remove(permission);
                                }
                              });
                            },
                    ),
                  ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _DataPermissionCard extends StatefulWidget {
  const _DataPermissionCard({super.key, required this.role});

  final TeamRole role;

  @override
  State<_DataPermissionCard> createState() => _DataPermissionCardState();
}

class _DataPermissionCardState extends State<_DataPermissionCard> {
  int _selected = 0;

  static const _scopes = [
    ('本团队及下属项目', '可访问当前团队下所有授权项目的数据'),
    ('仅参与的项目', '只能访问成员明确参与的项目'),
    ('仅本人创建的数据', '只能查看和导出由本人创建的数据'),
  ];

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AccountSectionTitle(
            title: '数据权限 · ${widget.role.name}',
            description: '控制该角色可以查看和导出的数据范围。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          for (final (index, scope) in _scopes.indexed)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                index == _selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: index == _selected
                    ? Theme.of(context).colorScheme.primary
                    : accountMuted(context),
              ),
              title: Text(scope.$1),
              subtitle: Text(scope.$2),
              onTap: () => setState(() => _selected = index),
            ),
          const SizedBox(height: RuQiSpacing.xs),
          Text(
            '当前数据范围：${_scopes[_selected].$1}',
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: accountMuted(context)),
          ),
        ],
      ),
    );
  }
}
