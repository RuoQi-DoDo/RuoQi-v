import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// 订阅计费（运营后台）——查看客户订阅、续费与计费流水。
class SubscriptionBillingPage extends StatelessWidget {
  const SubscriptionBillingPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('订阅计费')),
      body: SubscriptionBillingBody(store: store),
    );
  }
}

/// 订阅计费正文（供运营后台对话框右侧内容区内嵌展示）。
class SubscriptionBillingBody extends StatefulWidget {
  const SubscriptionBillingBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<SubscriptionBillingBody> createState() =>
      _SubscriptionBillingBodyState();
}

class _SubscriptionBillingBodyState extends State<SubscriptionBillingBody> {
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
  void didUpdateWidget(covariant SubscriptionBillingBody oldWidget) {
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
        final subscriptions = _store.subscriptions
            .where(
              (item) =>
                  (_status == '全部' || item.status == _status) &&
                  _matches(item, _query),
            )
            .toList(growable: false);
        final records = _store.billingRecords
            .where((item) => _matchesBilling(item, _query))
            .toList(growable: false);
        final active = _store.subscriptions
            .where((item) => item.status == '已开通')
            .length;
        final monthly = _store.subscriptions
            .where((item) => item.status != '已停用')
            .fold<int>(0, (sum, item) => sum + item.monthlyPrice);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '订阅计费',
                description: '查看客户订阅实例、续费状态与账单流水，并处理套餐变更。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '已开通订阅',
                    value: '$active',
                    note: '当前正常提供服务的实例',
                    highlight: active > 0,
                  ),
                  ReviewMetricCard(
                    label: '月度经常性收入',
                    value: '¥ $monthly',
                    note: '按有效订阅月费汇总',
                  ),
                  ReviewMetricCard(
                    label: '自动化续费',
                    value:
                        '${_store.subscriptions.where((item) => item.autoRenew).length}',
                    note: '已开启自动续费的订阅',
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
                            title: '客户订阅',
                            description:
                                '筛选结果 ${subscriptions.length} 条 · 共 '
                                '${_store.subscriptions.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: RuQiSearchField(
                                  key: const ValueKey(
                                    'billing-subscription-search',
                                  ),
                                  hintText: '搜索客户、应用、实例或套餐',
                                  controller: _searchController,
                                  onChanged: (value) =>
                                      setState(() => _query = value.trim()),
                                ),
                              ),
                              const SizedBox(width: RuQiSpacing.sm),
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
                                '已开通',
                                '续费待确认',
                                '退订待生效',
                                '已停用',
                              ])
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
                    if (subscriptions.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: '暂无符合条件的订阅',
                        description: '调整搜索关键词或订阅状态后重试。',
                      )
                    else
                      for (final (index, item) in subscriptions.indexed) ...[
                        _SubscriptionRow(
                          item: item,
                          onChangePlan: () => _changePlan(item),
                          onRenew: () => _renew(item),
                          onToggleRenew: () => _toggleAutoRenew(item),
                        ),
                        if (index != subscriptions.length - 1)
                          const Divider(height: 1),
                      ],
                  ],
                ),
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(RuQiSpacing.lg),
                      child: AccountSectionTitle(
                        title: '计费记录',
                        description: '最近账单与续费流水（${records.length} 条）',
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.description_outlined,
                        title: '暂无匹配的计费记录',
                        description: '调整搜索关键词后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [18, 24, 14, 12, 14, 18],
                        labels: ['时间', '客户', '应用', '金额', '状态', '方式'],
                      ),
                      for (final (index, item) in records.indexed)
                        AccountTableRow(
                          flex: const [18, 24, 14, 12, 14, 18],
                          showDivider: index != records.length - 1,
                          cells: [
                            Text(
                              item.date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.customerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text('¥ ${item.amount}'),
                            AccountStatusDot(
                              label: item.status,
                              color: item.status == '已支付'
                                  ? accountGreen
                                  : accountOrange,
                              filled: true,
                            ),
                            Text(
                              item.method,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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

  bool _matches(OperationsSubscription item, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      item.id,
      item.customerName,
      item.appName,
      item.instanceName,
      item.plan,
      item.status,
    ].any((text) => text.toLowerCase().contains(value));
  }

  bool _matchesBilling(OperationsBillingRecord item, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      item.id,
      item.customerName,
      item.appName,
      item.plan,
      item.status,
      item.method,
    ].any((text) => text.toLowerCase().contains(value));
  }

  Future<void> _changePlan(OperationsSubscription item) async {
    var plan = item.plan;
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text('变更套餐 · ${item.appName}'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${item.customerName} / ${item.instanceName}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<String>(
                  value: plan,
                  label: '目标套餐',
                  options: const [
                    RuQiSelectOption(value: '基础版', label: '基础版 · ¥499/月'),
                    RuQiSelectOption(value: '专业版', label: '专业版 · ¥999/月'),
                    RuQiSelectOption(value: '旗舰版', label: '旗舰版 · ¥1999/月'),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => plan = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  '变更确认后立即写入一条补差账单，并同步到对应订阅。',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(plan),
              child: const Text('确认变更'),
            ),
          ],
        ),
      ),
    );
    if (result == null || result == item.plan || !mounted) return;
    final price = switch (result) {
      '基础版' => 499,
      '专业版' => 999,
      _ => 1999,
    };
    _store.changeSubscriptionPlan(item.id, result, price);
    showAccountToast(context, '${item.appName} 已变更为 $result');
  }

  Future<void> _renew(OperationsSubscription item) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '手动续费',
      message:
          '将为 ${item.customerName} 的 ${item.appName} 续费一个月，'
          '金额 ¥${item.monthlyPrice}。',
      confirmLabel: '确认续费',
    );
    if (!confirmed || !mounted) return;
    _store.renewSubscription(item.id);
    showAccountToast(context, '${item.appName} 续费成功');
  }

  void _toggleAutoRenew(OperationsSubscription item) {
    _store.toggleAutoRenew(item.id);
    showAccountToast(context, item.autoRenew ? '已开启自动续费' : '已关闭自动续费');
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.item,
    required this.onChangePlan,
    required this.onRenew,
    required this.onToggleRenew,
  });

  final OperationsSubscription item;
  final VoidCallback onChangePlan;
  final VoidCallback onRenew;
  final VoidCallback onToggleRenew;

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (item.status) {
      '已开通' => accountGreen,
      '已停用' => accountOrange,
      _ => Theme.of(context).colorScheme.primary,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.layers_outlined,
              size: 21,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: RuQiSpacing.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${item.customerName} · ${item.appName}',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    AccountStatusDot(
                      label: item.status,
                      color: statusColor,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.instanceName} · ${item.plan} · ¥${item.monthlyPrice}/月 · '
                  '${item.seats} 个席位',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: 4),
                Text(
                  '到期 / 续费日：${item.renewDate} · '
                  '${item.autoRenew ? '自动续费已开启' : '自动续费已关闭'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: item.autoRenew ? accountGreen : accountOrange,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.xs,
            children: [
              TextButton(
                onPressed: onToggleRenew,
                child: Text(item.autoRenew ? '关闭自动续费' : '开启自动续费'),
              ),
              OutlinedButton(
                onPressed: onChangePlan,
                child: const Text('变更套餐'),
              ),
              FilledButton(onPressed: onRenew, child: const Text('续费')),
            ],
          ),
        ],
      ),
    );
  }
}
