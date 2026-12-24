import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 客户设置（运营后台）——维护客户基础信息和登录区域配置。
class TenantSettingsPage extends StatelessWidget {
  const TenantSettingsPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户设置')),
      body: TenantSettingsBody(store: store),
    );
  }
}

/// 客户设置正文（供运营后台对话框右侧内容区内嵌展示）。
class TenantSettingsBody extends StatefulWidget {
  const TenantSettingsBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TenantSettingsBody> createState() => _TenantSettingsBodyState();
}

class _TenantSettingsBodyState extends State<TenantSettingsBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  String? _selectedId;
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _domainController = TextEditingController();
  String _timezone = 'Asia/Shanghai';

  OperationsCustomer get _selected => _store.customers.firstWhere(
    (item) => item.id == _selectedId,
    orElse: () => _store.customers.first,
  );

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _selectedId = _store.customers.first.id;
    _loadSelected();
  }

  @override
  void didUpdateWidget(covariant TenantSettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _selectedId = _store.customers.first.id;
      _loadSelected();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _domainController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  void _loadSelected() {
    final customer = _selected;
    _nameController.text = customer.name;
    _descriptionController.text = customer.description;
    _domainController.text = customer.domain;
    _timezone = customer.timezone;
  }

  @override
  Widget build(BuildContext context) {
    final customer = _selected;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '客户设置',
            description: '维护客户名称、空间描述、访问域名与默认时区。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountSectionTitle(
                  title: '选择客户',
                  description: '每个客户空间独立保存基础资料与区域配置。',
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 420,
                  child: DropdownMenu<String>(
                    key: ValueKey('tenant-settings-${customer.id}'),
                    initialSelection: customer.id,
                    label: const Text('客户'),
                    leadingIcon: const Icon(Icons.domain_outlined, size: 18),
                    enableFilter: true,
                    enableSearch: true,
                    requestFocusOnTap: true,
                    expandedInsets: EdgeInsets.zero,
                    dropdownMenuEntries: [
                      for (final item in _store.customers)
                        DropdownMenuEntry(value: item.id, label: item.name),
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
                  key: const ValueKey('tenant-settings-name'),
                  controller: _nameController,
                  label: '客户名称',
                  isRequired: true,
                  hintText: '星云科技有限公司',
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  key: const ValueKey('tenant-settings-description'),
                  controller: _descriptionController,
                  label: '客户描述',
                  hintText: '用于 IAM 登录的云服务平台',
                  maxLines: 3,
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  key: const ValueKey('tenant-settings-domain'),
                  controller: _domainController,
                  label: '所属域名',
                  hintText: 'xingyun.example.com',
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<String>(
                  value: _timezone,
                  label: '时区',
                  options: const [
                    RuQiSelectOption(
                      value: 'Asia/Shanghai',
                      label: 'Asia/Shanghai (UTC+8)',
                    ),
                    RuQiSelectOption(value: 'UTC', label: 'UTC'),
                    RuQiSelectOption(
                      value: 'Europe/London',
                      label: 'Europe/London (UTC+0)',
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _timezone = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.lg),
                Row(
                  children: [
                    Text(
                      '客户编号：${customer.id} · 当前状态：${customer.status}',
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
      showAccountToast(context, '客户名称不能为空');
      return;
    }
    _store.updateCustomer(
      _selected.id,
      name: _nameController.text,
      description: _descriptionController.text,
      domain: _domainController.text,
      timezone: _timezone,
    );
    showAccountToast(context, '客户设置已保存');
  }
}
