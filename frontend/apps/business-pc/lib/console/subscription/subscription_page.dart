// 订阅与计费：客户侧订阅、续订和账单管理。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';
import '../workspace_store.dart';

class SubscriptionPage extends StatefulWidget {
  const SubscriptionPage({super.key, required this.consoleStore});

  final BusinessConsoleStore consoleStore;

  @override
  State<SubscriptionPage> createState() => _SubscriptionPageState();
}

class _SubscriptionPageState extends State<SubscriptionPage> {
  String _status = '全部';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.consoleStore,
      builder: (context, _) {
        final subscriptions = widget.consoleStore.subscriptions
            .where((item) => _status == '全部' || item.status == _status)
            .toList(growable: false);
        final activeCount = widget.consoleStore.subscriptions
            .where((item) => item.status != '退订审核中' && item.status != '已停用')
            .length;
        final monthly = widget.consoleStore.subscriptions
            .where((item) => item.status != '退订审核中')
            .fold<int>(0, (sum, item) => sum + item.monthlyPrice);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '订阅与计费',
                description: '查看当前团队订阅的应用实例、套餐、续费日期和账单记录。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  _MetricCard(
                    label: '有效订阅',
                    value: '$activeCount',
                    note: '当前可继续使用的应用实例',
                    highlight: true,
                  ),
                  _MetricCard(
                    label: '月度支出',
                    value: '¥ $monthly',
                    note: '按当前订阅套餐月费汇总',
                  ),
                  _MetricCard(
                    label: '自动续费',
                    value:
                        '${widget.consoleStore.subscriptions.where((item) => item.autoRenew).length}',
                    note: '到期前自动扣费',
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AccountSectionTitle(
                            title: '应用订阅',
                            description:
                                '筛选结果 ${subscriptions.length} 条 · 共 '
                                '${widget.consoleStore.subscriptions.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const [
                                '全部',
                                '已开通',
                                '已续费',
                                '变更已提交',
                                '退订审核中',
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
                        description: '切换上方状态筛选后重试。',
                      )
                    else
                      for (final (index, item) in subscriptions.indexed) ...[
                        _SubscriptionRow(
                          item: item,
                          onChangePlan: () => _changePlan(item),
                          onRenew: () => _renew(item),
                          onToggleAutoRenew: () => _toggleAutoRenew(item),
                          onCancel: () => _requestCancel(item),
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
                    const Padding(
                      padding: EdgeInsets.all(RuQiSpacing.lg),
                      child: AccountSectionTitle(
                        title: '账单记录',
                        description: '历史扣费、续费和套餐变更账单',
                      ),
                    ),
                    const Divider(height: 1),
                    const AccountTableHeader(
                      flex: [15, 23, 13, 12, 15, 22],
                      labels: ['时间', '应用', '套餐', '金额', '状态', '方式'],
                    ),
                    for (final (index, invoice)
                        in widget.consoleStore.invoices.indexed)
                      AccountTableRow(
                        flex: const [15, 23, 13, 12, 15, 22],
                        showDivider:
                            index != widget.consoleStore.invoices.length - 1,
                        cells: [
                          Text(invoice.date),
                          Text(
                            invoice.appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(invoice.plan),
                          Text('¥ ${invoice.amount}'),
                          AccountStatusDot(
                            label: invoice.status,
                            color: invoice.status == '已支付'
                                ? accountGreen
                                : accountOrange,
                            filled: true,
                          ),
                          Text(
                            invoice.method,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _changePlan(BusinessSubscriptionRecord item) async {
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
                  '${item.instanceName} 当前为 ${item.plan}（¥${item.monthlyPrice}/月）',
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
                  '提交后套餐变更将在下一个账期生效，并生成对应账单。',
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
              child: const Text('提交变更'),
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
    widget.consoleStore.changeSubscriptionPlan(item.id, result, price);
    showAccountToast(context, '${item.appName} 套餐变更已提交');
  }

  Future<void> _renew(BusinessSubscriptionRecord item) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '确认续费',
      message:
          '将为 ${item.appName} · ${item.instanceName} 续费一个月，'
          '金额 ¥${item.monthlyPrice}。',
      confirmLabel: '确认支付',
    );
    if (!confirmed || !mounted) return;
    widget.consoleStore.renewSubscription(item.id);
    showAccountToast(context, '${item.appName} 续费成功');
  }

  void _toggleAutoRenew(BusinessSubscriptionRecord item) {
    widget.consoleStore.toggleSubscriptionAutoRenew(item.id);
    showAccountToast(context, item.autoRenew ? '已开启自动续费' : '已关闭自动续费');
  }

  Future<void> _requestCancel(BusinessSubscriptionRecord item) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '申请退订',
      message: '退订申请会提交至平台商业运营审核，当前周期到期前仍可正常使用。',
      confirmLabel: '提交申请',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    widget.consoleStore.requestCancellation(item.id);
    showAccountToast(context, '退订申请已提交');
  }
}

class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow({
    required this.item,
    required this.onChangePlan,
    required this.onRenew,
    required this.onToggleAutoRenew,
    required this.onCancel,
  });

  final BusinessSubscriptionRecord item;
  final VoidCallback onChangePlan;
  final VoidCallback onRenew;
  final VoidCallback onToggleAutoRenew;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final active = item.status != '退订审核中';
    final color = active ? accountGreen : accountOrange;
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
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.layers_outlined, color: color, size: 21),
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
                      '${item.appName} · ${item.instanceName}',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    AccountStatusDot(
                      label: item.status,
                      color: color,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.plan} · ¥${item.monthlyPrice}/月 · ${item.seats} 个席位 · '
                  '续费日 ${item.renewDate}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: 4),
                Text(
                  item.autoRenew ? '自动续费已开启' : '自动续费已关闭',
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
                onPressed: onToggleAutoRenew,
                child: Text(item.autoRenew ? '关闭自动续费' : '开启自动续费'),
              ),
              TextButton(
                onPressed: active ? onCancel : null,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: const Text('申请退订'),
              ),
              OutlinedButton(
                onPressed: onChangePlan,
                child: const Text('变更套餐'),
              ),
              FilledButton(
                onPressed: active ? onRenew : null,
                child: const Text('续费'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.note,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String note;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 190,
      child: AccountPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: highlight ? context.accountPrimary : null,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
