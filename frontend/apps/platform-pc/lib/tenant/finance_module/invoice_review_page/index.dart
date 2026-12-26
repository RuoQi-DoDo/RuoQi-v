import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../../shared/audit_dialogs/audit_form_optional_dialog.dart';
import '../../shared/audit_dialogs/audit_form_required_dialog.dart';

const _reviewFilters = [
  InvoiceStatus.pending,
  InvoiceStatus.processing,
  InvoiceStatus.completed,
  InvoiceStatus.rejected,
  '全部',
];

Color _invoiceReviewStatusColor(BuildContext context, String status) {
  return switch (status) {
    InvoiceStatus.completed => accountGreen,
    InvoiceStatus.rejected => accountRed,
    InvoiceStatus.pending || InvoiceStatus.processing => accountOrange,
    _ => accountMuted(context),
  };
}

/// 开票审核（运营后台）——商业运营审核租户提交的开票申请。
class InvoiceReviewPage extends StatelessWidget {
  const InvoiceReviewPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('开票审核')),
      body: InvoiceReviewBody(store: store),
    );
  }
}

/// 开票审核正文（供商业运营控制台内嵌展示）。
class InvoiceReviewBody extends StatefulWidget {
  const InvoiceReviewBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<InvoiceReviewBody> createState() => _InvoiceReviewBodyState();
}

class _InvoiceReviewBodyState extends State<InvoiceReviewBody> {
  final _searchController = TextEditingController();
  String _query = '';
  String _status = InvoiceStatus.pending;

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
        final allRecords = billingStore.invoiceRecords;
        final records = billingStore.invoicesFor(
          status: _status,
          query: _query,
        );
        final pendingCount = allRecords
            .where((record) => record.status == InvoiceStatus.pending)
            .length;
        final processingCount = allRecords
            .where((record) => record.status == InvoiceStatus.processing)
            .length;
        final completedCount = allRecords
            .where((record) => record.status == InvoiceStatus.completed)
            .length;
        final rejectedCount = allRecords
            .where((record) => record.status == InvoiceStatus.rejected)
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '开票审核',
                description: '审核租户提交的开票申请；通过后进入开票流程，驳回需填写原因并同步租户端。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待审核申请',
                    value: '$pendingCount',
                    note: '等待商业运营审核',
                    highlight: pendingCount > 0,
                  ),
                  ReviewMetricCard(
                    label: '开票中',
                    value: '$processingCount',
                    note: '审核通过，等待开具',
                  ),
                  ReviewMetricCard(
                    label: '已完成',
                    value: '$completedCount',
                    note: '可下载电子发票',
                  ),
                  ReviewMetricCard(
                    label: '已驳回',
                    value: '$rejectedCount',
                    note: '需租户修改后重新申请',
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
                            title: '开票申请',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${allRecords.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('invoice-review-search'),
                            hintText: '搜索发票号、客户、发票抬头或状态',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in _reviewFilters)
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
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.fact_check_outlined,
                        title: '暂无符合条件的开票申请',
                        description: '调整搜索关键词或审核状态后重试。',
                      )
                    else
                      for (final (index, record) in records.indexed) ...[
                        _InvoiceReviewRow(
                          key: ValueKey('invoice-review-row-${record.id}'),
                          record: record,
                          onView: () => _view(record),
                          onApprove: () => _approve(record),
                          onReject: () => _reject(record),
                          onComplete: () => _complete(record),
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

  void _view(InvoiceRecord record) {
    showOperationsActionDialog(
      context,
      title: '开票详情',
      child: _InvoiceReviewDetailDialog(record: record),
      size: const Size(700, 600),
    );
  }

  void _approve(InvoiceRecord record) {
    showOperationsActionDialog(
      context,
      title: '开票审核',
      child: AuditFormOptionalDialog(
        subtitle:
            '${record.tenantName} · ${record.title} · ¥ ${record.amount} · '
            '${record.invoiceType.label}',
        onConfirm: (note) {
          widget.store.billingStore.approveInvoice(record.id, note: note);
          showAccountToast(context, '${record.tenantName} 的开票申请已通过');
        },
      ),
      size: const Size(700, 600),
    );
  }

  void _reject(InvoiceRecord record) {
    showOperationsActionDialog(
      context,
      title: '开票审核',
      child: AuditFormRequiredDialog(
        subtitle:
            '${record.tenantName} · ${record.title} · ¥ ${record.amount} · '
            '${record.invoiceType.label}',
        confirmLabel: '驳回',
        onConfirm: (note) {
          widget.store.billingStore.rejectInvoice(record.id, reason: note);
          showAccountToast(context, '${record.tenantName} 的开票申请已驳回');
        },
      ),
      size: const Size(700, 600),
    );
  }

  Future<void> _complete(InvoiceRecord record) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '完成开票',
      message:
          '确认将 ${record.tenantName} 的发票 ¥ ${record.amount} 标记为已完成开具吗？'
          '完成后租户可下载电子发票。',
      confirmLabel: '完成开票',
    );
    if (!confirmed || !mounted) return;
    widget.store.billingStore.completeInvoice(record.id);
    showAccountToast(context, '${record.tenantName} 的发票已完成开具');
  }
}

class _InvoiceReviewRow extends StatelessWidget {
  const _InvoiceReviewRow({
    super.key,
    required this.record,
    required this.onView,
    required this.onApprove,
    required this.onReject,
    required this.onComplete,
  });

  final InvoiceRecord record;
  final VoidCallback onView;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _invoiceReviewStatusColor(context, record.status);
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
                      record.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AccountStatusDot(
                      label: record.status,
                      color: color,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.tenantName} · ${record.id}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accountMuted(context),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${record.invoiceType.label} · ¥ ${record.amount} · '
                  '${record.mode.label} · 申请时间 ${record.appliedAt}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accountMuted(context),
                    height: 1.45,
                  ),
                ),
                if (record.reviewNote.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    '${record.isRejected ? '驳回原因' : '审核说明'}：'
                    '${record.reviewNote}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: record.isRejected
                          ? theme.colorScheme.error
                          : accountMuted(context),
                      height: 1.45,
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
                key: ValueKey('invoice-review-view-${record.id}'),
                onPressed: onView,
                child: const Text('查看'),
              ),
              if (record.isPending) ...[
                FilledButton(
                  key: ValueKey('invoice-review-approve-${record.id}'),
                  onPressed: onApprove,
                  child: const Text('通过'),
                ),
                OutlinedButton(
                  key: ValueKey('invoice-review-reject-${record.id}'),
                  onPressed: onReject,
                  child: const Text('驳回'),
                ),
              ],
              if (record.canComplete)
                FilledButton(
                  key: ValueKey('invoice-review-complete-${record.id}'),
                  onPressed: onComplete,
                  child: const Text('完成开票'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InvoiceReviewDetailDialog extends StatelessWidget {
  const _InvoiceReviewDetailDialog({required this.record});

  final InvoiceRecord record;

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
              '开票详情\n',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Text(
              '${record.tenantName} · ${record.id}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
            const SizedBox(height: RuQiSpacing.lg),
            AccountPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ReviewDetailRow(label: '开票金额：', value: '¥ ${record.amount}'),
                  ReviewDetailRow(
                    label: '开票类型：',
                    value: record.invoiceType.label,
                  ),
                  ReviewDetailRow(label: '开票方式：', value: record.mode.label),
                  ReviewDetailRow(label: '发票抬头：', value: record.title),
                  ReviewDetailRow(
                    label: '抬头类型：',
                    value: record.titleType.label,
                  ),
                  ReviewDetailRow(
                    label: '纳税人识别号：',
                    value: record.taxpayerId.isEmpty ? '—' : record.taxpayerId,
                  ),
                  ReviewDetailRow(label: '接收邮箱：', value: record.email),
                  ReviewDetailRow(
                    label: '备注信息：',
                    value: record.remark.isEmpty ? '—' : record.remark,
                  ),
                  ReviewDetailRow(label: '申请时间：', value: record.appliedAt),
                  ReviewDetailRow(
                    label: '开票状态：',
                    value: record.status,
                    valueColor: _invoiceReviewStatusColor(
                      context,
                      record.status,
                    ),
                  ),
                  ReviewDetailRow(
                    label: '审核时间：',
                    value: record.reviewedAt.isEmpty
                        ? '尚未审核'
                        : record.reviewedAt,
                  ),
                  ReviewDetailRow(
                    label: '审核说明：',
                    value: record.reviewNote.isEmpty
                        ? '暂无审核说明'
                        : record.reviewNote,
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
