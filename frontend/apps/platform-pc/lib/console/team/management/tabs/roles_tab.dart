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
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onSave;

  @override
  State<RolesTab> createState() => RolesTabState();
}

class RolesTabState extends State<RolesTab> {
  int _mode = 0;

  @override
  Widget build(BuildContext context) {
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
        if (_mode == 1) const _PermissionMatrix(),
        if (_mode == 2) const _DataPermissionCard(),
      ],
    );
  }

  Widget _roleList(BuildContext context) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AccountTableHeader(
            flex: [24, 16, 14, 28, 18],
            labels: ['角色名称', '标识', '成员', '说明', '操作'],
          ),
          for (final (index, role) in widget.roles.indexed)
            AccountTableRow(
              flex: const [24, 16, 14, 28, 18],
              showDivider: index != widget.roles.length - 1,
              cells: [
                Row(
                  children: [
                    AccountAvatar(label: role.name, size: 28),
                    const SizedBox(width: RuQiSpacing.sm),
                    Text(role.name),
                  ],
                ),
                Text(role.code),
                Text('${role.members} 人'),
                Text(
                  role.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                PopupMenuButton<String>(
                  tooltip: '角色操作',
                  icon: const Icon(Icons.more_horiz_rounded, size: 18),
                  onSelected: (value) {
                    if (value == 'edit') widget.onEdit();
                    if (value == 'delete') widget.onDelete();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('编辑角色')),
                    PopupMenuItem(value: 'delete', child: Text('删除角色组')),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PermissionMatrix extends StatefulWidget {
  const _PermissionMatrix();

  @override
  State<_PermissionMatrix> createState() => _PermissionMatrixState();
}

class _PermissionMatrixState extends State<_PermissionMatrix> {
  final _checked = <String>{'用户查看', '团队查看', '应用查看', '应用配置'};

  @override
  Widget build(BuildContext context) {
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
          const AccountSectionTitle(
            title: '项目管理员',
            description: '勾选该角色可以访问的功能。管理员与所有用户为系统默认角色。',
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
                      value: _checked.contains(permission),
                      onChanged: (value) {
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

class _DataPermissionCard extends StatelessWidget {
  const _DataPermissionCard();

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AccountSectionTitle(
            title: '数据权限',
            description: '控制角色可以查看的数据范围。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.radio_button_checked_rounded),
            title: Text('本团队及下属项目'),
            subtitle: Text('可访问当前团队下所有授权项目的数据'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.radio_button_off_rounded),
            title: Text('仅参与的项目'),
            subtitle: Text('只能访问成员明确参与的项目'),
          ),
          const ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.radio_button_off_rounded),
            title: Text('仅本人创建的数据'),
          ),
        ],
      ),
    );
  }
}
