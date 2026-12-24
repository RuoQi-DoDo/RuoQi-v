import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 应用设置（运营后台）——维护客户应用名称、Key 与描述。
class ProjectSettingsPage extends StatelessWidget {
  const ProjectSettingsPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('应用设置')),
      body: ProjectSettingsBody(store: store),
    );
  }
}

/// 应用设置正文（供运营后台对话框右侧内容区内嵌展示）。
class ProjectSettingsBody extends StatefulWidget {
  const ProjectSettingsBody({super.key, this.store, this.initialAppId});

  final OperationsStore? store;
  final String? initialAppId;

  @override
  State<ProjectSettingsBody> createState() => _ProjectSettingsBodyState();
}

class _ProjectSettingsBodyState extends State<ProjectSettingsBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  String? _selectedId;
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _keyController;

  OperationsApp get _selected => _store.apps.firstWhere(
    (item) => item.id == _selectedId,
    orElse: () => _store.apps.first,
  );

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _selectedId = widget.initialAppId ?? _store.apps.first.id;
    _keyController = TextEditingController();
    _loadSelected();
  }

  @override
  void didUpdateWidget(covariant ProjectSettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store ||
        oldWidget.initialAppId != widget.initialAppId) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _selectedId = widget.initialAppId ?? _store.apps.first.id;
      _loadSelected();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _keyController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  void _loadSelected() {
    final app = _selected;
    _nameController.text = app.name;
    _descriptionController.text = app.description;
    _keyController.text = app.key;
  }

  @override
  Widget build(BuildContext context) {
    final app = _selected;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '应用设置',
            description: '维护客户应用的基础信息、应用 Key 与业务描述。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '选择应用',
                  description: '应用 Key 是客户侧接入该应用的稳定标识。',
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 460,
                  child: DropdownMenu<String>(
                    key: ValueKey('project-settings-${app.id}'),
                    initialSelection: app.id,
                    label: const Text('应用'),
                    leadingIcon: const Icon(Icons.apps_outlined, size: 18),
                    enableFilter: true,
                    enableSearch: true,
                    requestFocusOnTap: true,
                    expandedInsets: EdgeInsets.zero,
                    dropdownMenuEntries: [
                      for (final item in _store.apps)
                        DropdownMenuEntry(
                          value: item.id,
                          label: '${item.name} · ${item.customerName}',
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
                  key: const ValueKey('project-settings-name'),
                  controller: _nameController,
                  label: '应用名称',
                  isRequired: true,
                  hintText: '官网门户',
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  key: const ValueKey('project-settings-key'),
                  controller: _keyController,
                  label: '应用 Key',
                  readOnly: true,
                  hintText: 'web-portal',
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  key: const ValueKey('project-settings-description'),
                  controller: _descriptionController,
                  label: '应用描述',
                  hintText: '对外展示的公司官网门户',
                  maxLines: 3,
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextFormField(
                  initialValue: app.customerName,
                  enabled: false,
                  decoration: const InputDecoration(labelText: '所属客户'),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                Row(
                  children: [
                    Text(
                      '当前状态：${app.status} · 创建于 ${app.createdAt}',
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
      showAccountToast(context, '应用名称不能为空');
      return;
    }
    _store.updateApp(
      _selected.id,
      name: _nameController.text,
      description: _descriptionController.text,
    );
    showAccountToast(context, '应用设置已保存');
  }
}
