// 订阅计费：客户侧订阅账单、扣费与套餐变更记录。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';
import '../workspace_store.dart';

class BillingPage extends StatefulWidget {
  const BillingPage({
    super.key,
    required this.consoleStore,
    this.onOpenSubscription,
  });

  final BusinessConsoleStore consoleStore;
  final VoidCallback? onOpenSubscription;

  @override
  State<BillingPage> createState() => _BillingPageState();
}

class _BillingPageState extends State<BillingPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String _status = '全部';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BusinessInvoiceRecord> _filtered(List<BusinessInvoiceRecord> invoices) {
    final query = _query.trim().toLowerCase();
    return invoices
        .where(
          (invoice) =>
              (_status == '全部' || invoice.status == _status) &&
              (query.isEmpty ||
                  [
                    invoice.id,
                    invoice.date,
                    invoice.appName,
                    invoice.plan,
                    invoice.status,
                    invoice.method,
                  ].any((value) => value.toLowerCase().contains(query))),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.consoleStore,
      builder: (context, _) {
        final invoices = _filtered(widget.consoleStore.invoices);
        final paidTotal = widget.consoleStore.invoices
            .where((invoice) => invoice.status == '已支付')
            .fold<int>(0, (sum, invoice) => sum + invoice.amount);
        final pendingCount = widget.consoleStore.invoices
            .where((invoice) => invoice.status != '已支付')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '订阅计费',
                description: '查看团队订阅产生的扣费、续费和套餐变更账单。',
                actions: [
                  TextButton.icon(
                    onPressed: widget.onOpenSubscription,
                    icon: const Icon(Icons.layers_outlined, size: 17),
                    label: const Text('查看我的订阅'),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  _BillingMetricCard(
                    label: '已支付金额',
                    value: '¥ $paidTotal',
                    note: '历史账单累计实付',
                    highlight: true,
                  ),
                  _BillingMetricCard(
                    label: '账单总数',
                    value: '${widget.consoleStore.invoices.length}',
                    note: '包含续费与套餐变更账单',
                  ),
                  _BillingMetricCard(
                    label: '待确认账单',
                    value: '$pendingCount',
                    note: '套餐变更或续费产生的待处理记录',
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
                            title: '账单记录',
                            description:
                                '筛选结果 ${invoices.length} 条 · 共 '
                                '${widget.consoleStore.invoices.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('billing-invoice-search'),
                            hintText: '搜索账单编号、应用、套餐、状态或支付方式',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const ['全部', '已支付', '待确认'])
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
                    if (invoices.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: '暂无符合条件的账单',
                        description: '调整搜索关键词或账单状态后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [14, 22, 12, 12, 14, 18, 8],
                        labels: ['时间', '应用', '套餐', '金额', '状态', '方式', '操作'],
                      ),
                      for (final (index, invoice) in invoices.indexed)
                        AccountTableRow(
                          key: ValueKey('billing-invoice-${invoice.id}'),
                          flex: const [14, 22, 12, 12, 14, 18, 8],
                          showDivider: index != invoices.length - 1,
                          cells: [
                            Text(
                              invoice.date,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              invoice.appName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              invoice.plan,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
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
                            TextButton(
                              onPressed: () => _showInvoice(context, invoice),
                              child: const Text('查看'),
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

  void _showInvoice(BuildContext context, BusinessInvoiceRecord invoice) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('账单详情 · ${invoice.id}'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountInfoRow(
                icon: Icons.apps_outlined,
                title: invoice.appName,
                description: '${invoice.plan} · ${invoice.method}',
              ),
              AccountInfoRow(
                icon: Icons.payments_outlined,
                title: '¥ ${invoice.amount}',
                description:
                    '${invoice.date} · ${invoice.status == '已支付' ? '支付成功' : '等待确认'}',
              ),
              AccountInfoRow(
                icon: Icons.receipt_long_outlined,
                title: invoice.id,
                description: '账单编号',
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

class _BillingMetricCard extends StatelessWidget {
  const _BillingMetricCard({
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
