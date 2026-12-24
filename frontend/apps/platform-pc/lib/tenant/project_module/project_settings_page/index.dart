import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

const _appPermissionOptions = [
  ('应用查看', '允许查看应用概览、状态与基础运行信息'),
  ('成员访问', '允许团队成员进入应用并使用授权功能'),
  ('数据导出', '允许导出应用内的业务数据和操作记录'),
  ('集成配置', '允许配置服务端集成、Webhook 与访问密钥'),
];

/// 应用设置（运营后台）——按应用查看配置、访问权限和运行状态。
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
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String? _selectedId;
  String _query = '';
  int _section = 0;
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late final TextEditingController _keyController;
  Set<String> _permissions = {};

  List<OperationsApp> get _filteredApps {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return _store.apps;
    return _store.apps
        .where(
          (app) =>
              app.name.toLowerCase().contains(query) ||
              app.key.toLowerCase().contains(query) ||
              app.customerName.toLowerCase().contains(query) ||
              app.id.toLowerCase().contains(query) ||
              (_store
                      .qualificationForApp(app.id)
                      ?.companyName
                      .toLowerCase()
                      .contains(query) ??
                  false) ||
              (_store
                      .qualificationForApp(app.id)
                      ?.status
                      .toLowerCase()
                      .contains(query) ??
                  false),
        )
        .toList(growable: false);
  }

  OperationsApp? get _selected {
    if (_store.apps.isEmpty) return null;
    return _store.apps.firstWhere(
      (item) => item.id == _selectedId,
      orElse: () => _store.apps.first,
    );
  }

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _selectedId =
        widget.initialAppId ??
        (_store.apps.isEmpty ? null : _store.apps.first.id);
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
      _selectedId =
          widget.initialAppId ??
          (_store.apps.isEmpty ? null : _store.apps.first.id);
      _loadSelected();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _keyController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  void _loadSelected() {
    final app = _selected;
    if (app == null) {
      _nameController.clear();
      _descriptionController.clear();
      _keyController.clear();
      _permissions = {};
      return;
    }
    _nameController.text = app.name;
    _descriptionController.text = app.description;
    _keyController.text = app.key;
    _permissions = Set<String>.of(app.permissions);
  }

  void _selectApp(OperationsApp app) {
    setState(() {
      _selectedId = app.id;
      _loadSelected();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final selected = _selected;
        if (selected == null) {
          return const AccountEmptyState(
            icon: Icons.apps_outage_outlined,
            title: '暂无可配置应用',
            description: '在应用列表中新建应用后，可在这里维护配置和访问权限。',
          );
        }
        final apps = _filteredApps;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '应用设置',
                description: '按应用维护基础资料、访问权限与运行状态，配置会同步到客户侧控制台。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              LayoutBuilder(
                builder: (context, constraints) {
                  final master = _buildAppList(context, apps, selected);
                  final detail = _buildAppDetail(context, selected);
                  if (constraints.maxWidth < 760) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        master,
                        const SizedBox(height: RuQiSpacing.md),
                        detail,
                      ],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(width: 300, child: master),
                      const SizedBox(width: RuQiSpacing.md),
                      Expanded(child: detail),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAppList(
    BuildContext context,
    List<OperationsApp> apps,
    OperationsApp selected,
  ) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(RuQiSpacing.md),
            child: AccountSectionTitle(
              title: '客户应用',
              description: '共 ${_store.apps.length} 个应用',
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.md,
              0,
              RuQiSpacing.md,
              RuQiSpacing.md,
            ),
            child: RuQiSearchField(
              key: const ValueKey('project-settings-search'),
              hintText: '搜索应用、Key、客户或企业资质',
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          const Divider(height: 1),
          if (apps.isEmpty)
            const AccountEmptyState(
              icon: Icons.search_off_rounded,
              title: '没有匹配的应用',
              description: '调整搜索关键词后重试。',
            )
          else
            for (final app in apps)
              _AppSelectionTile(
                app: app,
                selected: app.id == selected.id,
                onTap: () => _selectApp(app),
              ),
        ],
      ),
    );
  }

  Widget _buildAppDetail(BuildContext context, OperationsApp app) {
    final statusColor = app.status == '运行中' ? accountGreen : accountOrange;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Row(
            children: [
              AccountAvatar(label: app.name, size: 42, logo: true),
              const SizedBox(width: RuQiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.name,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${app.id} · ${app.key} · ${app.customerName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: accountMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
              AccountStatusDot(
                label: app.status,
                color: statusColor,
                filled: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        Wrap(
          spacing: RuQiSpacing.xs,
          runSpacing: RuQiSpacing.xs,
          children: [
            ChoiceChip(
              key: const ValueKey('project-settings-section-basic'),
              label: const Text('基本信息'),
              selected: _section == 0,
              onSelected: (_) => setState(() => _section = 0),
            ),
            ChoiceChip(
              key: const ValueKey('project-settings-section-permissions'),
              label: const Text('访问权限'),
              selected: _section == 1,
              onSelected: (_) => setState(() => _section = 1),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AnimatedSwitcher(
          duration: RuQiMotion.resolve(context, RuQiMotion.fast),
          child: KeyedSubtree(
            key: ValueKey('project-settings-${app.id}-$_section'),
            child: _section == 0
                ? _buildBasicInfo(context, app)
                : _buildPermissions(context, app),
          ),
        ),
      ],
    );
  }

  Widget _buildBasicInfo(BuildContext context, OperationsApp app) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '基本信息',
            description: '应用名称、Key 和描述会展示在客户侧工作台与应用详情中。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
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
            helperText: '应用 Key 由平台生成，用于客户侧稳定识别该应用',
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
            decoration: const InputDecoration(
              labelText: '所属客户',
              helperText: '应用归属客户不可在此直接变更',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextFormField(
            key: ValueKey(
              'project-qualification-${app.id}-'
              '${_store.qualificationForApp(app.id)?.status ?? '未认证'}',
            ),
            initialValue:
                _store.qualificationForApp(app.id)?.companyName ?? '未关联企业资质',
            enabled: false,
            decoration: InputDecoration(
              labelText: '关联企业资质',
              helperText:
                  '资质状态：'
                  '${_store.qualificationForApp(app.id)?.status ?? '未认证'}',
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          const Divider(height: 1),
          const SizedBox(height: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.sm,
            runSpacing: RuQiSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '当前状态：${app.status} · 创建于 ${app.createdAt}',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: accountMuted(context)),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: RuQiSpacing.xs,
            runSpacing: RuQiSpacing.xs,
            children: [
              OutlinedButton(
                onPressed: _toggleStatus,
                style: OutlinedButton.styleFrom(
                  foregroundColor: app.status == '运行中'
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
                child: Text(app.status == '运行中' ? '停用应用' : '启用应用'),
              ),
              AccountOutlineButton(
                label: '还原',
                onPressed: () => setState(_loadSelected),
              ),
              AccountPrimaryButton(label: '保存', onPressed: _save),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPermissions(BuildContext context, OperationsApp app) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountSectionTitle(
            title: '访问权限',
            description: '控制客户团队在 business-pc 中可使用的能力。',
            trailing: AccountStatusDot(
              label: '${_permissions.length} / ${_appPermissionOptions.length}',
              color: Theme.of(context).colorScheme.primary,
              filled: true,
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: RuQiSpacing.xs),
          for (final permission in _appPermissionOptions)
            Material(
              type: MaterialType.transparency,
              child: CheckboxListTile(
                key: ValueKey('project-permission-${permission.$1}'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(permission.$1),
                subtitle: Text(permission.$2),
                value: _permissions.contains(permission.$1),
                onChanged: (checked) {
                  setState(() {
                    if (checked == true) {
                      _permissions.add(permission.$1);
                    } else {
                      _permissions.remove(permission.$1);
                    }
                  });
                },
              ),
            ),
          const SizedBox(height: RuQiSpacing.md),
          Align(
            alignment: Alignment.centerRight,
            child: AccountPrimaryButton(
              label: '保存权限',
              onPressed: () {
                _store.updateAppPermissions(app.id, _permissions);
                showAccountToast(context, '${app.name} 访问权限已保存');
              },
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    final app = _selected;
    if (app == null) return;
    if (_nameController.text.trim().isEmpty) {
      showAccountToast(context, '应用名称不能为空');
      return;
    }
    _store.updateApp(
      app.id,
      name: _nameController.text,
      description: _descriptionController.text,
    );
    showAccountToast(context, '应用设置已保存');
  }

  Future<void> _toggleStatus() async {
    final app = _selected;
    if (app == null) return;
    final disabling = app.status == '运行中';
    if (!disabling) {
      final qualification = _store.qualificationForApp(app.id);
      if (qualification?.status != '审核通过') {
        showAccountToast(
          context,
          '客户企业资质${qualification?.status ?? '未认证'}，暂不能启用应用',
        );
        return;
      }
    }
    final confirmed = await showAccountConfirmDialog(
      context,
      title: disabling ? '停用应用' : '启用应用',
      message: disabling
          ? '停用后客户将无法访问 ${app.name}，已有配置与历史数据不会删除。'
          : '启用后 ${app.name} 会重新出现在客户侧工作台。',
      confirmLabel: disabling ? '停用' : '启用',
      danger: disabling,
    );
    if (!confirmed || !mounted) return;
    _store.toggleAppStatus(app.id);
    showAccountToast(context, disabling ? '应用已停用' : '应用已启用');
  }
}

class _AppSelectionTile extends StatelessWidget {
  const _AppSelectionTile({
    required this.app,
    required this.selected,
    required this.onTap,
  });

  final OperationsApp app;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.md,
            vertical: RuQiSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? theme.colorScheme.primaryContainer
                : Colors.transparent,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              AccountAvatar(
                label: app.name,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 32,
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.customerName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              AccountStatusDot(
                label: app.status,
                color: app.status == '运行中' ? accountGreen : accountOrange,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
