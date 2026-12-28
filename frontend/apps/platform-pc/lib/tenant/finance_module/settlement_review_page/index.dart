import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../../shared/audit_dialogs/audit_form_optional_dialog.dart';
import '../../shared/audit_dialogs/audit_form_required_dialog.dart';

enum _PaymentReviewType { settlement, refund }

enum _PaymentReviewStage { pending, processing, completed, closed, all }

const _reviewStageFilters = [
  (_PaymentReviewStage.pending, '待处理', 'pending'),
  (_PaymentReviewStage.processing, '处理中', 'processing'),
  (_PaymentReviewStage.completed, '已完成', 'completed'),
  (_PaymentReviewStage.closed, '已关闭', 'closed'),
  (_PaymentReviewStage.all, '全部', 'all'),
];

const _reviewTypeFilters = [
  (null, '全部类型', 'all'),
  (_PaymentReviewType.settlement, '结算付款', 'settlement'),
  (_PaymentReviewType.refund, '退款', 'refund'),
];

Color _infoColor(BuildContext context) {
  final theme = Theme.of(context);
  return theme.extension<RuQiThemeExtension>()?.info ??
      theme.colorScheme.primary;
}

/// 付款审核（运营后台）——审核平台向租户支付的结算与退款。
class SettlementReviewPage extends StatelessWidget {
  const SettlementReviewPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('付款审核')),
      body: SettlementReviewBody(store: store),
    );
  }
}

class SettlementReviewBody extends StatefulWidget {
  const SettlementReviewBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<SettlementReviewBody> createState() => _SettlementReviewBodyState();
}

class _SettlementReviewBodyState extends State<SettlementReviewBody> {
  final _searchController = TextEditingController();
  String _query = '';
  _PaymentReviewStage _stage = _PaymentReviewStage.pending;
  _PaymentReviewType? _type;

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
        final allRecords = <_PaymentReviewRecord>[
          for (final bill in billingStore.settlementBills)
            _PaymentReviewRecord.fromSettlement(bill),
          for (final request in billingStore.refundRequests)
            _PaymentReviewRecord.fromRefund(request),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final records = allRecords.where((record) {
          if (_stage != _PaymentReviewStage.all && record.stage != _stage) {
            return false;
          }
          if (_type != null && record.type != _type) return false;
          return record.matchesQuery(_query);
        }).toList();
        final pendingCount = allRecords
            .where((record) => record.stage == _PaymentReviewStage.pending)
            .length;
        final processingCount = allRecords
            .where((record) => record.stage == _PaymentReviewStage.processing)
            .length;
        final completedCount = allRecords
            .where((record) => record.stage == _PaymentReviewStage.completed)
            .length;
        final closedCount = allRecords
            .where((record) => record.stage == _PaymentReviewStage.closed)
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '付款审核',
                description: '统一审核平台向租户支付的结算与退款；结算通过后进入批量付款，退款通过后可完成退款。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待处理',
                    value: '$pendingCount',
                    note: '等待商业运营审核',
                    highlight: pendingCount > 0,
                  ),
                  ReviewMetricCard(
                    label: '处理中',
                    value: '$processingCount',
                    note: '已通过审核，等待批量付款或退款到账',
                  ),
                  ReviewMetricCard(
                    label: '已完成',
                    value: '$completedCount',
                    note: '付款或退款已到账',
                  ),
                  ReviewMetricCard(
                    label: '已关闭',
                    value: '$closedCount',
                    note: '已取消或已驳回',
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
                            title: '付款流水',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${allRecords.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('settlement-review-search'),
                            hintText: '搜索单号、客户、类型、付款方式或状态',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final (stage, label, key)
                                  in _reviewStageFilters)
                                ChoiceChip(
                                  key: ValueKey('settlement-review-stage-$key'),
                                  label: Text(label),
                                  selected: _stage == stage,
                                  onSelected: (_) =>
                                      setState(() => _stage = stage),
                                ),
                            ],
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final (type, label, key)
                                  in _reviewTypeFilters)
                                ChoiceChip(
                                  key: ValueKey('settlement-review-type-$key'),
                                  label: Text(label),
                                  selected: _type == type,
                                  onSelected: (_) =>
                                      setState(() => _type = type),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.account_balance_wallet_outlined,
                        title: '暂无符合条件的付款流水',
                        description: '调整搜索关键词、业务类型或处理状态后重试。',
                      )
                    else
                      for (final (index, record) in records.indexed) ...[
                        _PaymentReviewRow(
                          key: ValueKey('settlement-review-row-${record.id}'),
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

  void _view(_PaymentReviewRecord record) {
    showOperationsActionDialog(
      context,
      title: '付款详情',
      child: _PaymentReviewDetailDialog(record: record),
      size: const Size(700, 600),
    );
  }

  void _approve(_PaymentReviewRecord record) {
    showOperationsActionDialog(
      context,
      title: '付款审核',
      child: AuditFormOptionalDialog(
        subtitle:
            '${record.typeLabel} · ${record.tenantName} · '
            '¥ ${record.amount} · ${record.id}',
        onConfirm: (note) {
          if (record.isRefund) {
            widget.store.billingStore.approveRefundRequest(
              record.id,
              note: note,
            );
          } else {
            widget.store.billingStore.approveSettlementBill(
              record.id,
              note: note,
            );
          }
          showAccountToast(
            context,
            '${record.tenantName} 的${record.typeLabel}已通过',
          );
        },
      ),
      size: const Size(700, 600),
    );
  }

  void _reject(_PaymentReviewRecord record) {
    showOperationsActionDialog(
      context,
      title: '付款审核',
      child: AuditFormRequiredDialog(
        subtitle:
            '${record.typeLabel} · ${record.tenantName} · '
            '¥ ${record.amount} · ${record.id}',
        confirmLabel: '驳回',
        onConfirm: (note) {
          if (record.isRefund) {
            widget.store.billingStore.rejectRefundRequest(
              record.id,
              reason: note,
            );
          } else {
            widget.store.billingStore.rejectSettlementBill(
              record.id,
              reason: note,
            );
          }
          showAccountToast(
            context,
            '${record.tenantName} 的${record.typeLabel}已驳回',
          );
        },
      ),
      size: const Size(700, 600),
    );
  }

  Future<void> _complete(_PaymentReviewRecord record) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '完成退款',
      message:
          '确认将 ${record.tenantName} 的退款 ¥ ${record.amount} 标记为已退款吗？'
          '完成后租户端将展示实际退款金额。',
      confirmLabel: '完成退款',
    );
    if (!confirmed || !mounted) return;
    widget.store.billingStore.completeRefundRequest(record.id);
    showAccountToast(context, '${record.tenantName} 的退款已完成');
  }
}

class _PaymentReviewRecord {
  const _PaymentReviewRecord({
    required this.type,
    required this.id,
    required this.tenantName,
    required this.amount,
    required this.actualAmount,
    required this.status,
    required this.method,
    required this.cycle,
    required this.createdAt,
    required this.reviewNote,
    required this.reviewedAt,
    required this.reason,
    required this.remark,
    required this.applicationName,
    this.applicationId = '',
    this.settlementOrderIds = const [],
  });

  factory _PaymentReviewRecord.fromSettlement(SettlementBill bill) {
    return _PaymentReviewRecord(
      type: _PaymentReviewType.settlement,
      id: bill.id,
      tenantName: bill.tenantName,
      amount: bill.amount,
      actualAmount: 0,
      status: bill.status,
      method: bill.method,
      cycle: bill.cycle,
      createdAt: bill.createdAt,
      reviewNote: bill.reviewNote,
      reviewedAt: bill.reviewedAt,
      reason: '',
      remark: bill.remark,
      applicationName: bill.applicationName,
      applicationId: bill.applicationId,
      settlementOrderIds: bill.settlementOrderIds,
    );
  }

  factory _PaymentReviewRecord.fromRefund(RefundRequest request) {
    return _PaymentReviewRecord(
      type: _PaymentReviewType.refund,
      id: request.id,
      tenantName: request.tenantName,
      amount: request.amount,
      actualAmount: request.actualAmount,
      status: request.status,
      method: '原路退回',
      cycle: '',
      createdAt: request.appliedAt,
      reviewNote: request.reviewNote,
      reviewedAt: request.reviewedAt,
      reason: request.reason,
      remark: '',
      applicationName: request.applicationName,
    );
  }

  final _PaymentReviewType type;
  final String id;
  final String tenantName;
  final int amount;
  final int actualAmount;
  final String status;
  final String method;
  final String cycle;
  final String createdAt;
  final String reviewNote;
  final String reviewedAt;
  final String reason;
  final String remark;
  final String applicationName;
  final String applicationId;
  final List<String> settlementOrderIds;

  bool get isRefund => type == _PaymentReviewType.refund;

  String get typeLabel => isRefund ? '退款' : '结算付款';

  String get applicationLabel {
    final normalized = applicationName.trim();
    if (applicationId.isEmpty) {
      if (normalized.isEmpty ||
          normalized == '租户空间' ||
          normalized == '控制台') {
        return '控制台（不属于任何应用）';
      }
      return normalized;
    }
    return '$normalized · 编号 $applicationId';
  }

  String get orderAssociationLabel {
    if (settlementOrderIds.isEmpty) return '';
    return ' · ${settlementOrderIds.length} 笔已完成结算订单';
  }

  String get methodLabel {
    if (isRefund || cycle.isEmpty) return method;
    return '$method · $cycle';
  }

  _PaymentReviewStage get stage {
    if (isRefund) {
      return switch (status) {
        RefundRequestStatus.pending => _PaymentReviewStage.pending,
        RefundRequestStatus.processing => _PaymentReviewStage.processing,
        RefundRequestStatus.completed => _PaymentReviewStage.completed,
        _ => _PaymentReviewStage.closed,
      };
    }
    return switch (status) {
      SettlementBillStatus.processing => _PaymentReviewStage.pending,
      SettlementBillStatus.approved => _PaymentReviewStage.processing,
      SettlementBillStatus.success => _PaymentReviewStage.completed,
      _ => _PaymentReviewStage.closed,
    };
  }

  bool get canApprove => stage == _PaymentReviewStage.pending;

  bool get canReject => stage == _PaymentReviewStage.pending;

  bool get canComplete => isRefund && status == RefundRequestStatus.processing;

  Color statusColor(BuildContext context) {
    if (isRefund) {
      return switch (status) {
        RefundRequestStatus.completed => accountGreen,
        RefundRequestStatus.rejected => accountRed,
        RefundRequestStatus.processing => _infoColor(context),
        _ => accountOrange,
      };
    }
    return switch (status) {
      SettlementBillStatus.success => accountGreen,
      SettlementBillStatus.processing => accountOrange,
      SettlementBillStatus.approved => _infoColor(context),
      _ => accountRed,
    };
  }

  bool matchesQuery(String query) {
    final keyword = query.trim().toLowerCase();
    if (keyword.isEmpty) return true;
    return [
      id,
      tenantName,
      typeLabel,
      amount.toString(),
      actualAmount.toString(),
      status,
      method,
      cycle,
      applicationName,
      applicationId,
      ...settlementOrderIds,
      reviewNote,
      reason,
      createdAt,
    ].any((value) => value.toLowerCase().contains(keyword));
  }
}

class _PaymentReviewRow extends StatelessWidget {
  const _PaymentReviewRow({
    super.key,
    required this.record,
    required this.onView,
    required this.onApprove,
    required this.onReject,
    required this.onComplete,
  });

  final _PaymentReviewRecord record;
  final VoidCallback onView;
  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = record.statusColor(context);
    final typeColor = record.isRefund
        ? _infoColor(context)
        : theme.colorScheme.primary;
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
            child: Icon(
              record.isRefund
                  ? Icons.currency_exchange_rounded
                  : Icons.account_balance_wallet_outlined,
              color: color,
              size: 21,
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
                      '${record.tenantName} · ¥ ${record.amount}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AccountStatusDot(
                      label: record.typeLabel,
                      color: typeColor,
                      filled: true,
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
                  '${record.id} · ${record.applicationLabel}'
                  '${record.orderAssociationLabel} · '
                  '${record.methodLabel} · '
                  '${record.createdAt}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accountMuted(context),
                  ),
                ),
                if (record.isRefund) ...[
                  const SizedBox(height: 5),
                  Text(
                    '退款理由：${record.reason.isEmpty ? '未填写' : record.reason}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountMuted(context),
                      height: 1.45,
                    ),
                  ),
                ] else if (record.remark.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    '申请备注：${record.remark}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountMuted(context),
                      height: 1.45,
                    ),
                  ),
                ],
                if (record.reviewNote.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    '${record.stage == _PaymentReviewStage.closed ? '驳回原因' : '审核说明'}：'
                    '${record.reviewNote}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: record.stage == _PaymentReviewStage.closed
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
                key: ValueKey('settlement-review-view-${record.id}'),
                onPressed: onView,
                child: const Text('查看'),
              ),
              if (record.canApprove) ...[
                FilledButton(
                  key: ValueKey('settlement-review-approve-${record.id}'),
                  onPressed: onApprove,
                  child: const Text('通过'),
                ),
                OutlinedButton(
                  key: ValueKey('settlement-review-reject-${record.id}'),
                  onPressed: onReject,
                  child: const Text('驳回'),
                ),
              ],
              if (record.canComplete)
                FilledButton(
                  key: ValueKey('settlement-review-complete-${record.id}'),
                  onPressed: onComplete,
                  child: const Text('完成退款'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentReviewDetailDialog extends StatelessWidget {
  const _PaymentReviewDetailDialog({required this.record});

  final _PaymentReviewRecord record;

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
              '付款详情\n',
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
                  ReviewDetailRow(label: '所属租户：', value: record.tenantName),
                  ReviewDetailRow(label: '业务类型：', value: record.typeLabel),
                  ReviewDetailRow(
                    label: '所属应用：',
                    value: record.applicationLabel,
                  ),
                  if (!record.isRefund &&
                      record.settlementOrderIds.isNotEmpty)
                    ReviewDetailRow(
                      label: '已完成结算订单：',
                      value:
                          '${record.settlementOrderIds.length} 笔 · '
                          '${record.settlementOrderIds.join('、')}',
                    ),
                  ReviewDetailRow(
                    label: record.isRefund ? '应退金额：' : '付款金额：',
                    value: '¥ ${record.amount}',
                  ),
                  if (record.isRefund)
                    ReviewDetailRow(
                      label: '实退金额：',
                      value: record.actualAmount == 0
                          ? '—'
                          : '¥ ${record.actualAmount}',
                    ),
                  ReviewDetailRow(label: '付款方式：', value: record.method),
                  if (!record.isRefund && record.cycle.isNotEmpty)
                    ReviewDetailRow(label: '结算周期：', value: record.cycle),
                  if (record.isRefund)
                    ReviewDetailRow(
                      label: '退款理由：',
                      value: record.reason.isEmpty ? '未填写' : record.reason,
                    ),
                  if (!record.isRefund && record.remark.isNotEmpty)
                    ReviewDetailRow(label: '申请备注：', value: record.remark),
                  ReviewDetailRow(
                    label: record.isRefund ? '申请时间：' : '创建时间：',
                    value: record.createdAt,
                  ),
                  ReviewDetailRow(
                    label: '处理状态：',
                    value: record.status,
                    valueColor: record.statusColor(context),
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
