// 团队基础设置。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../models/team_models.dart';

class TeamSettingsTab extends StatefulWidget {
  const TeamSettingsTab({
    super.key,
    required this.team,
    required this.onSave,
    this.initialDescription = '负责跨境店铺、供应链与团队协作。',
  });

  final TeamItem team;
  final String initialDescription;
  final void Function(String name, String description) onSave;

  @override
  State<TeamSettingsTab> createState() => _TeamSettingsTabState();
}

class _TeamSettingsTabState extends State<TeamSettingsTab> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.team.name);
    _descriptionController = TextEditingController(
      text: widget.initialDescription,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '基础信息',
                description: '团队名称和简介会展示给团队成员。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              RuQiTextField(
                key: const ValueKey('team-settings-name'),
                controller: _nameController,
                label: '团队名称',
                isRequired: true,
                hintText: '深圳XX科技有限公司',
                errorText: _nameError,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextFormField(
                initialValue: widget.team.id,
                readOnly: true,
                decoration: const InputDecoration(labelText: '团队 ID'),
              ),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(
                key: const ValueKey('team-settings-description'),
                controller: _descriptionController,
                label: '团队简介',
                hintText: '负责跨境店铺和供应链协作。',
                maxLines: 3,
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Align(
                alignment: Alignment.centerRight,
                child: AccountPrimaryButton(label: '保存设置', onPressed: _save),
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              AccountInfoRow(
                icon: Icons.shield_outlined,
                title: '团队安全',
                description: '团队密钥、登录策略和成员验证方式',
                onTap: () => _showSecurity(context),
              ),
              const Divider(height: 1),
              AccountInfoRow(
                icon: Icons.history_rounded,
                title: '操作日志',
                description: '查看团队设置和成员权限的变更记录',
                onTap: () => _showLogs(context),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = '团队名称不能为空');
      return;
    }
    widget.onSave(name, _descriptionController.text.trim());
  }

  void _showSecurity(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('团队安全'),
        content: const SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CheckboxListTile(
                value: true,
                onChanged: null,
                contentPadding: EdgeInsets.zero,
                title: Text('管理员必须启用多因素认证'),
              ),
              CheckboxListTile(
                value: true,
                onChanged: null,
                contentPadding: EdgeInsets.zero,
                title: Text('邀请链接默认 7 天过期'),
              ),
              CheckboxListTile(
                value: false,
                onChanged: null,
                contentPadding: EdgeInsets.zero,
                title: Text('允许成员自行申请加入项目'),
              ),
            ],
          ),
        ),
        actions: [
          AccountPrimaryButton(
            label: '知道了',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  void _showLogs(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('团队操作日志'),
        content: SizedBox(
          width: 560,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              AccountInfoRow(
                icon: Icons.person_add_alt_1_outlined,
                title: '邀请成员 chenxiao@example.com',
                description: '管理员 · 2 小时前',
              ),
              Divider(height: 1),
              AccountInfoRow(
                icon: Icons.admin_panel_settings_outlined,
                title: '更新“项目管理员”权限',
                description: '所有者 · 昨天 16:20',
              ),
              Divider(height: 1),
              AccountInfoRow(
                icon: Icons.vpn_key_outlined,
                title: '创建团队服务端密钥',
                description: '管理员 · 3 天前',
              ),
            ],
          ),
        ),
        actions: [
          AccountPrimaryButton(
            label: '关闭',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }
}
