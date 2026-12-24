import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../project_settings_page/index.dart';

/// 客户应用（运营后台）——管理客户创建的业务应用。
class ProjectListPage extends StatelessWidget {
  const ProjectListPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户应用')),
      body: ProjectListBody(store: store),
    );
  }
}

/// 客户应用正文（供运营后台对话框右侧内容区内嵌展示）。
class ProjectListBody extends StatefulWidget {
  const ProjectListBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<ProjectListBody> createState() => _ProjectListBodyState();
}

class _ProjectListBodyState extends State<ProjectListBody> {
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
  void didUpdateWidget(covariant ProjectListBody oldWidget) {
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
        final apps = _store.apps
            .where(
              (app) =>
                  (_status == '全部' || app.status == _status) &&
                  _matches(app, _query),
            )
            .toList(growable: false);
        final running = _store.apps
            .where((item) => item.status == '运行中')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '客户应用',
                description: '查看客户创建的业务应用、所属客户与运行状态。',
                actions: [
                  AccountPrimaryButton(
                    label: '新建应用',
                    icon: Icons.add_rounded,
                    onPressed: _createApp,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '应用总数',
                    value: '${_store.apps.length}',
                    note: '平台登记的全部应用',
                  ),
                  ReviewMetricCard(
                    label: '运行中',
                    value: '$running',
                    note: '当前可正常访问',
                    highlight: running > 0,
                  ),
                  ReviewMetricCard(
                    label: '已停用',
                    value: '${_store.apps.length - running}',
                    note: '停止对外提供服务',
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
                            title: '应用列表',
                            description:
                                '筛选结果 ${apps.length} 条 · 共 '
                                '${_store.apps.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RuQiSearchField(
                                  hintText: '搜索应用名称、Key、客户或分类',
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
                              for (final status in const ['全部', '运行中', '已停用'])
                                ChoiceChip(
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
                    if (apps.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.apps_outage_outlined,
                        title: '暂无符合条件的应用',
                        description: '调整搜索关键词或运行状态后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [23, 12, 22, 12, 17, 14],
                        labels: ['应用名称', '应用 Key', '所属客户', '状态', '创建时间', '操作'],
                      ),
                      for (final (index, app) in apps.indexed)
                        AccountTableRow(
                          key: ValueKey('project-list-row-${app.id}'),
                          flex: const [23, 12, 22, 12, 17, 14],
                          showDivider: index != apps.length - 1,
                          cells: [
                            Row(
                              children: [
                                AccountAvatar(label: app.name, size: 28),
                                const SizedBox(width: RuQiSpacing.xs),
                                Expanded(
                                  child: Text(
                                    app.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              app.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RuQiTextStyles.mono,
                            ),
                            Text(
                              app.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              app.status,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              app.createdAt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            RuQiRowActionsMenu(
                              actions: [
                                RuQiRowAction('查看', () => _showDetail(app)),
                                RuQiRowAction('设置', () => _openSettings(app)),
                                RuQiRowAction(
                                  app.status == '运行中' ? '停用' : '启用',
                                  () => _toggle(app),
                                ),
                                RuQiRowAction('删除', () => _delete(app)),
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

  bool _matches(OperationsApp app, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      app.id,
      app.name,
      app.key,
      app.customerName,
      app.category,
      app.status,
      app.description,
    ].any((item) => item.toLowerCase().contains(value));
  }

  void _showDetail(OperationsApp app) {
    showOperationsActionDialog(
      context,
      title: '应用详情',
      child: ListView(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        children: [
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountSectionTitle(
                  title: app.name,
                  description: '${app.id} · ${app.key}',
                ),
                const SizedBox(height: RuQiSpacing.md),
                AccountInfoRow(
                  icon: Icons.domain_outlined,
                  title: app.customerName,
                  description: '应用归属客户',
                ),
                AccountInfoRow(
                  icon: Icons.category_outlined,
                  title: app.category,
                  description: '应用分类',
                ),
                AccountInfoRow(
                  icon: app.status == '运行中'
                      ? Icons.check_circle_outline_rounded
                      : Icons.pause_circle_outline_rounded,
                  title: app.status,
                  description: '创建于 ${app.createdAt}',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  app.description,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openSettings(OperationsApp app) {
    showOperationsActionDialog(
      context,
      title: '应用设置',
      child: ProjectSettingsBody(store: _store, initialAppId: app.id),
    );
  }

  Future<void> _toggle(OperationsApp app) async {
    final disabling = app.status == '运行中';
    final confirmed = await showAccountConfirmDialog(
      context,
      title: disabling ? '停用应用' : '启用应用',
      message: disabling
          ? '停用后客户将无法访问 ${app.name}，历史数据不会删除。'
          : '启用后 ${app.name} 将恢复对外提供服务。',
      confirmLabel: disabling ? '停用' : '启用',
      danger: disabling,
    );
    if (!confirmed || !mounted) return;
    _store.toggleAppStatus(app.id);
    showAccountToast(context, disabling ? '应用已停用' : '应用已启用');
  }

  Future<void> _delete(OperationsApp app) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '删除应用',
      message: '确定删除 ${app.name} 吗？删除后客户无法再访问该应用。',
      confirmLabel: '删除',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    _store.deleteApp(app.id);
    showAccountToast(context, '应用已删除');
  }

  Future<void> _createApp() async {
    var name = '';
    var appKey = '';
    var description = '';
    var customerName = _store.customers.first.name;
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('新建应用'),
          content: SizedBox(
            width: 500,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RuQiTextField(
                  key: const ValueKey('new-app-name'),
                  label: '应用名称',
                  isRequired: true,
                  hintText: '例如：客户运营中心',
                  onChanged: (value) => name = value,
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  key: const ValueKey('new-app-key'),
                  label: '应用 Key',
                  isRequired: true,
                  hintText: '例如：customer-center',
                  onChanged: (value) => appKey = value,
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
                    if (value != null) {
                      setDialogState(() => customerName = value);
                    }
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  label: '应用描述',
                  hintText: '简要说明应用用途',
                  maxLines: 2,
                  onChanged: (value) => description = value,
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
                if (name.trim().isEmpty || appKey.trim().isEmpty) {
                  showAccountToast(dialogContext, '请填写应用名称和 Key');
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('创建应用'),
            ),
          ],
        ),
      ),
    );
    if (created == true && mounted) {
      _store.createApp(
        name: name,
        key: appKey,
        customerName: customerName,
        description: description,
      );
      showAccountToast(context, '应用 ${name.trim()} 已创建');
    }
  }
}
