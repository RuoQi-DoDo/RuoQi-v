import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';

/// 客户列表（运营后台）——可搜索、筛选并管理客户状态。
class TenantListPage extends StatelessWidget {
  const TenantListPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户列表')),
      body: TenantListBody(store: store),
    );
  }
}

/// 客户列表正文（供运营后台对话框右侧内容区内嵌展示）。
class TenantListBody extends StatefulWidget {
  const TenantListBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TenantListBody> createState() => _TenantListBodyState();
}

class _TenantListBodyState extends State<TenantListBody> {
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
  void didUpdateWidget(covariant TenantListBody oldWidget) {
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
        final records = _store.customers
            .where(
              (item) =>
                  (_status == '全部' || item.status == _status) &&
                  _matches(item, _query),
            )
            .toList(growable: false);
        final activeCount = _store.customers
            .where((item) => item.status == '活跃')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '客户空间',
                description: '查看平台客户空间、负责人、订阅版本与账号状态。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '客户总数',
                    value: '${_store.customers.length}',
                    note: '当前平台登记客户',
                  ),
                  ReviewMetricCard(
                    label: '活跃客户',
                    value: '$activeCount',
                    note: '可正常登录与使用服务',
                    highlight: activeCount > 0,
                  ),
                  ReviewMetricCard(
                    label: '已锁定',
                    value: '${_store.customers.length - activeCount}',
                    note: '暂停登录或服务',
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
                            title: '客户空间列表',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${_store.customers.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RuQiSearchField(
                                  key: const ValueKey('customer-list-search'),
                                  hintText: '搜索客户名称、负责人、邮箱或域名',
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
                              for (final status in const ['全部', '活跃', '已锁定'])
                                ChoiceChip(
                                  key: ValueKey('customer-status-$status'),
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
                        icon: Icons.domain_disabled_outlined,
                        title: '没有符合条件的客户',
                        description: '调整搜索关键词或客户状态后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [25, 14, 14, 15, 16, 16],
                        labels: ['客户名称', '负责人', '版本', '状态', '创建时间', '操作'],
                      ),
                      for (final (index, customer) in records.indexed)
                        AccountTableRow(
                          key: ValueKey('customer-row-${customer.id}'),
                          flex: const [25, 14, 14, 15, 16, 16],
                          showDivider: index != records.length - 1,
                          cells: [
                            Row(
                              children: [
                                AccountAvatar(label: customer.name, size: 28),
                                const SizedBox(width: RuQiSpacing.xs),
                                Expanded(
                                  child: Text(
                                    customer.name,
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
                              customer.owner,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              customer.plan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AccountStatusDot(
                              label: customer.status,
                              color: customer.status == '活跃'
                                  ? accountGreen
                                  : accountOrange,
                              filled: true,
                            ),
                            Text(
                              customer.createdAt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            RuQiRowActionsMenu(
                              actions: [
                                RuQiRowAction(
                                  '查看详情',
                                  () => _showDetail(customer),
                                ),
                                RuQiRowAction(
                                  customer.status == '活跃' ? '锁定客户' : '解除锁定',
                                  () => _toggleStatus(customer),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Row(
                children: [
                  Text(
                    _query.isEmpty && _status == '全部'
                        ? '共 23 条，第 1 / 5 页'
                        : '筛选结果 ${records.length} 条',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Spacer(),
                  const OutlinedButton(onPressed: null, child: Text('上一页')),
                  const SizedBox(width: RuQiSpacing.xs),
                  const OutlinedButton(onPressed: null, child: Text('下一页')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  bool _matches(OperationsCustomer customer, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      customer.id,
      customer.name,
      customer.owner,
      customer.email,
      customer.domain,
      customer.plan,
      customer.status,
    ].any((item) => item.toLowerCase().contains(value));
  }

  void _showDetail(OperationsCustomer customer) {
    showOperationsActionDialog(
      context,
      title: '客户详情',
      child: ListView(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        children: [
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountSectionTitle(
                  title: customer.name,
                  description: '${customer.id} · ${customer.domain}',
                ),
                const SizedBox(height: RuQiSpacing.md),
                _InfoLine(label: '客户负责人', value: customer.owner),
                _InfoLine(label: '联系邮箱', value: customer.email),
                _InfoLine(label: '客户时区', value: customer.timezone),
                _InfoLine(label: '订阅版本', value: customer.plan),
                _InfoLine(
                  label: '成员 / 应用',
                  value: '${customer.memberCount} 人 · ${customer.appCount} 个应用',
                ),
                _InfoLine(label: '客户描述', value: customer.description),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleStatus(OperationsCustomer customer) async {
    final locking = customer.status == '活跃';
    final confirmed = await showAccountConfirmDialog(
      context,
      title: locking ? '锁定客户' : '解除锁定',
      message: locking
          ? '锁定后该客户空间内的成员将无法登录，已有订阅不会自动取消。'
          : '解除锁定后，该客户空间的成员可以恢复登录。',
      confirmLabel: locking ? '锁定客户' : '解除锁定',
      danger: locking,
    );
    if (!confirmed || !mounted) return;
    _store.toggleCustomerStatus(customer.id);
    showAccountToast(context, locking ? '客户已锁定' : '客户已解除锁定');
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: RuQiSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 112,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
