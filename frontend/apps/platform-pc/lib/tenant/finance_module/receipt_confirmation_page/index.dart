import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../../shared/audit_dialogs/audit_form_optional_dialog.dart';
import '../../shared/audit_dialogs/audit_form_required_dialog.dart';

const _receiptReviewFilters = <(String, String)>[
  (RechargeBillStatus.pending, '待确认到账'),
  (RechargeBillStatus.success, '已到账'),
  (RechargeBillStatus.cancelled, '已退回'),
  ('全部', '全部'),
];

Color _receiptReviewStatusColor(BuildContext context, String status) {
  return switch (status) {
    RechargeBillStatus.success => accountGreen,
    RechargeBillStatus.cancelled => accountRed,
    RechargeBillStatus.pending => accountOrange,
    _ => accountMuted(context),
  };
}

String _receiptReviewStatusLabel(String status) {
  return switch (status) {
    RechargeBillStatus.pending => '待确认到账',
    RechargeBillStatus.success => '已到账',
    RechargeBillStatus.cancelled => '已退回',
    _ => status,
  };
}

/// 收款确认（运营后台）——核对并确认客户对公转账收款。
class ReceiptConfirmationPage extends StatelessWidget {
  const ReceiptConfirmationPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('收款确认')),
      body: ReceiptConfirmationBody(store: store),
    );
  }
}

class ReceiptConfirmationBody extends StatefulWidget {
  const ReceiptConfirmationBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<ReceiptConfirmationBody> createState() =>
      _ReceiptConfirmationBodyState();
}

class _ReceiptConfirmationBodyState extends State<ReceiptConfirmationBody> {
  final _searchController = TextEditingController();
  String _query = '';
  String _status = RechargeBillStatus.pending;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store.billingStore,
      builder: (context, _) {
        final billingStore = widget.store.billingStore;
        final allRecords = billingStore
            .billsFor(kind: RechargeBillKind.recharge)
            .where((bill) => bill.method == '对公转账')
            .toList(growable: false);
        final records = billingStore
            .billsFor(
              kind: RechargeBillKind.recharge,
              status: _status,
              query: _query,
            )
            .where((bill) => bill.method == '对公转账')
            .toList(growable: false);
        final pendingCount = allRecords
            .where((bill) => bill.status == RechargeBillStatus.pending)
            .length;
        final approvedCount = allRecords
            .where((bill) => bill.status == RechargeBillStatus.success)
            .length;
        final rejectedCount = allRecords
            .where((bill) => bill.status == RechargeBillStatus.cancelled)
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '收款确认',
                description: '核对租户提交的对公转账银行流水；确认到账后计入账户余额，异常可退回。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待确认到账',
                    value: '$pendingCount',
                    note: '等待财务核对银行流水',
                    highlight: pendingCount > 0,
                  ),
                  ReviewMetricCard(
                    label: '已到账',
                    value: '$approvedCount',
                    note: '已计入账户余额',
                  ),
                  ReviewMetricCard(
                    label: '已退回',
                    value: '$rejectedCount',
                    note: '未计入账户余额',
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
                            title: '对公转账待确认',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${allRecords.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('receipt-confirmation-search'),
                            hintText: '搜索订单号、付款户名、流水号或客户',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final (status, label)
                                  in _receiptReviewFilters)
                                ChoiceChip(
                                  label: Text(label),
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
                        icon: Icons.account_balance_outlined,
                        title: '暂无符合条件的对公转账',
                        description: '调整搜索关键词或到账状态后重试。',
                      )
                    else
                      for (final (index, bill) in records.indexed) ...[
                        _ArrivalConfirmationRow(
                          key: ValueKey('receipt-confirmation-row-${bill.id}'),
                          bill: bill,
                          onView: () => _view(bill),
                          onApprove: () => _approve(bill),
                          onReject: () => _reject(bill),
                        ),
                        if (index != records.length - 1)
                          const Divider(height: 1),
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

  void _view(RechargeBill bill) {
    showOperationsActionDialog(
      context,
      title: '到账详情',
      child: _ArrivalConfirmationDetailDialog(bill: bill),
      size: const Size(700, 600),
    );
  }

  void _approve(RechargeBill bill) {
    showOperationsActionDialog(
      context,
      title: '收款确认',
      child: AuditFormOptionalDialog(
        subtitle: '${bill.tenantName} · ¥ ${bill.amount} · ${bill.id}',
        onConfirm: (note) {
          widget.store.billingStore.approveRechargeBill(bill.id, note: note);
          showAccountToast(context, '${bill.tenantName} 的对公转账已确认到账');
        },
      ),
      size: const Size(700, 600),
    );
  }

  void _reject(RechargeBill bill) {
    showOperationsActionDialog(
      context,
      title: '收款确认',
      child: AuditFormRequiredDialog(
        subtitle: '${bill.tenantName} · ¥ ${bill.amount} · ${bill.id}',
        confirmLabel: '退回',
        onConfirm: (note) {
          widget.store.billingStore.rejectRechargeBill(bill.id, reason: note);
          showAccountToast(context, '${bill.tenantName} 的对公转账已退回');
        },
      ),
      size: const Size(700, 600),
    );
  }
}

class _ArrivalConfirmationRow extends StatelessWidget {
  const _ArrivalConfirmationRow({
    super.key,
    required this.bill,
    required this.onView,
    required this.onApprove,
    required this.onReject,
  });

  final RechargeBill bill;
  final VoidCallback onView;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _receiptReviewStatusColor(context, bill.status);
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
            child: Icon(Icons.receipt_long_outlined, color: color, size: 21),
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
                      '${bill.tenantName} · ¥ ${bill.amount}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AccountStatusDot(
                      label: _receiptReviewStatusLabel(bill.status),
                      color: color,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${bill.id} · 付款户名 ${bill.payerName.isEmpty ? '未填写' : bill.payerName} · '
                  '流水号 ${bill.bankSerial.isEmpty ? '未填写' : bill.bankSerial}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accountMuted(context),
                  ),
                ),
                if (bill.reviewNote.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    '${bill.status == RechargeBillStatus.cancelled ? '退回原因' : '确认说明'}：'
                    '${bill.reviewNote}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: bill.status == RechargeBillStatus.cancelled
                          ? theme.colorScheme.error
                          : accountMuted(context),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.xs,
            runSpacing: RuQiSpacing.xs,
            children: [
              TextButton(
                key: ValueKey('receipt-confirmation-view-${bill.id}'),
                onPressed: onView,
                child: const Text('查看'),
              ),
              if (bill.isPending) ...[
                FilledButton(
                  key: ValueKey('receipt-confirmation-approve-${bill.id}'),
                  onPressed: onApprove,
                  child: const Text('确认到账'),
                ),
                OutlinedButton(
                  key: ValueKey('receipt-confirmation-reject-${bill.id}'),
                  onPressed: onReject,
                  child: const Text('退回'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _ArrivalConfirmationDetailDialog extends StatelessWidget {
  const _ArrivalConfirmationDetailDialog({required this.bill});

  final RechargeBill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 700,
      height: 600,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '到账详情\n',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Text(
              '${bill.tenantName} · ${bill.id}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
            const SizedBox(height: RuQiSpacing.lg),
            AccountPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReviewDetailRow(label: '所属客户：', value: bill.tenantName),
                  ReviewDetailRow(label: '账单类型：', value: bill.kind.label),
                  ReviewDetailRow(label: '收款金额：', value: '¥ ${bill.amount}'),
                  ReviewDetailRow(label: '支付方式：', value: bill.method),
                  ReviewDetailRow(
                    label: '付款户名：',
                    value: bill.payerName.isEmpty ? '—' : bill.payerName,
                  ),
                  ReviewDetailRow(
                    label: '银行流水号：',
                    value: bill.bankSerial.isEmpty ? '—' : bill.bankSerial,
                  ),
                  ReviewDetailRow(
                    label: '汇款时间：',
                    value: bill.remittanceTime.isEmpty
                        ? bill.createdAt
                        : bill.remittanceTime,
                  ),
                  ReviewDetailRow(
                    label: '汇款附言：',
                    value: bill.remark.isEmpty ? '—' : bill.remark,
                  ),
                  ReviewDetailRow(
                    label: '到账状态：',
                    value: _receiptReviewStatusLabel(bill.status),
                    valueColor: _receiptReviewStatusColor(context, bill.status),
                  ),
                  ReviewDetailRow(
                    label: '确认时间：',
                    value: bill.reviewedAt.isEmpty ? '尚未确认' : bill.reviewedAt,
                  ),
                  ReviewDetailRow(
                    label: '确认说明：',
                    value: bill.reviewNote.isEmpty ? '暂无审核说明' : bill.reviewNote,
                    showDivider: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
