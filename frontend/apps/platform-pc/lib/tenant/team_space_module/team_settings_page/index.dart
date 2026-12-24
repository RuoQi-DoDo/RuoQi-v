import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 团队设置（运营后台）——维护客户团队基础信息与默认角色。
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
  late OperationsStore _store;
  late bool _ownsStore;
  String? _selectedId;
  String _defaultRole = '成员';
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  OperationsTeam get _selected => _store.teams.firstWhere(
    (item) => item.id == _selectedId,
    orElse: () => _store.teams.first,
  );

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _selectedId = widget.initialTeamId ?? _store.teams.first.id;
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
      _selectedId = widget.initialTeamId ?? _store.teams.first.id;
      _loadSelected();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  void _loadSelected() {
    final team = _selected;
    _nameController.text = team.name;
    _descriptionController.text = team.description;
  }

  @override
  Widget build(BuildContext context) {
    final team = _selected;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '团队设置',
            description: '维护客户团队名称、简介与默认角色配置。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '选择团队',
                  description: '团队设置仅作用于当前选中的客户团队。',
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 420,
                  child: DropdownMenu<String>(
                    key: ValueKey('team-settings-${team.id}'),
                    initialSelection: team.id,
                    label: const Text('客户团队'),
                    leadingIcon: const Icon(Icons.groups_2_outlined, size: 18),
                    enableFilter: true,
                    enableSearch: true,
                    requestFocusOnTap: true,
                    expandedInsets: EdgeInsets.zero,
                    dropdownMenuEntries: [
                      for (final item in _store.teams)
                        DropdownMenuEntry(
                          value: item.id,
                          label: '${item.customerName} · ${item.name}',
                        ),
                    ],
                    onSelected: (value) {
                      if (value == null) return;
                      setState(() {
                        _selectedId = value;
                        _loadSelected();
                      });
                    },
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                const Divider(height: 1),
                const SizedBox(height: RuQiSpacing.lg),
                const Text(
                  '基本信息',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  key: const ValueKey('team-settings-name'),
                  controller: _nameController,
                  label: '团队名称',
                  isRequired: true,
                  hintText: '星云研发团队',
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
                Row(
                  children: [
                    Text(
                      '所属客户：${team.customerName} · 所有者：${team.owner}',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: accountMuted(context)),
                    ),
                    const Spacer(),
                    AccountOutlineButton(
                      label: '还原',
                      onPressed: () => setState(_loadSelected),
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    AccountPrimaryButton(label: '保存', onPressed: _save),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_nameController.text.trim().isEmpty) {
      showAccountToast(context, '团队名称不能为空');
      return;
    }
    _store.updateTeam(
      _selected.id,
      name: _nameController.text,
      description: _descriptionController.text,
    );
    showAccountToast(context, '团队设置已保存');
  }
}
