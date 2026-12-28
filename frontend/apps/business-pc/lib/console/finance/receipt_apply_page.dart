// 收款申请：租户按平台付款策略提交收款申请，审核通过后进入收款账单。
import 'package:flutter/services.dart';
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';
import '../workspace_store.dart';

const _payoutMethods = ['银行转账', '微信', '支付宝'];
const _consoleApplicationId = 'console';
const _consoleApplicationName = '控制台';
const _consoleScopeLabel = '控制台（不属于任何应用）';
const _consoleApplication = _ReceiptApplicationOption(
  id: _consoleApplicationId,
  name: _consoleApplicationName,
  isConsole: true,
);
const _consoleApplications = [
  _ReceiptApplicationOption(id: 'tos-advertiser', name: 'TOS广告主'),
  _ReceiptApplicationOption(id: 'tos-store', name: 'TOS店铺'),
];
const _fallbackSubscribedApplications = [
  _ReceiptApplicationOption(id: 'tospinomall', name: 'TospinoMall'),
  _ReceiptApplicationOption(id: 'toswms', name: 'TosWMS'),
  _ReceiptApplicationOption(id: 'toserp', name: 'TosERP'),
];

class _ReceiptApplicationOption {
  const _ReceiptApplicationOption({
    required this.id,
    required this.name,
    this.isConsole = false,
  });

  final String id;
  final String name;
  final bool isConsole;

  String get applicationName => isConsole ? _consoleApplicationName : name;

  String get selectLabel =>
      isConsole ? _consoleScopeLabel : '$name · 编号 $id';
}

class ReceiptApplyPage extends StatefulWidget {
  const ReceiptApplyPage({
    super.key,
    required this.billingStore,
    this.consoleStore,
    this.tenantName = defaultBusinessTenantName,
    this.initialApply = false,
  });

  final BillingInvoiceStore billingStore;
  final BusinessConsoleStore? consoleStore;
  final String tenantName;
  final bool initialApply;

  @override
  State<ReceiptApplyPage> createState() => _ReceiptApplyPageState();
}

class _ReceiptApplyPageState extends State<ReceiptApplyPage> {
  final _amountController = TextEditingController(text: '500');
  final _remarkController = TextEditingController();
  String _selectedApplicationId = _consoleApplicationId;
  String? _selectedMethod;
  String? _amountError;
  Set<String> _selectedIds = <String>{};
  late bool _applying;

  @override
  void initState() {
    super.initState();
    _applying = widget.initialApply;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  List<String> _enabledMethods(PaymentRuleConfig rules) {
    return [
      for (final method in _payoutMethods)
        if (rules.payoutMethods.contains(method)) method,
    ];
  }

  List<_ReceiptApplicationOption> _applicationOptions() {
    final options = <_ReceiptApplicationOption>[_consoleApplication];
    final seenIds = <String>{_consoleApplicationId};

    void addOption(_ReceiptApplicationOption option) {
      if (seenIds.add(option.id)) options.add(option);
    }

    for (final option in _consoleApplications) {
      addOption(option);
    }
    final consoleStore = widget.consoleStore;
    if (consoleStore != null) {
      for (final subscription in consoleStore.subscriptions) {
        if (subscription.status == '已开通' || subscription.status == '已授权') {
          addOption(
            _ReceiptApplicationOption(
              id: subscription.appId,
              name: subscription.appName,
            ),
          );
        }
      }
    } else {
      for (final option in _fallbackSubscribedApplications) {
        addOption(option);
      }
    }
    return options;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.billingStore,
      builder: (context, _) {
        return _applying
            ? _buildApplyView(context)
            : _buildRecordsView(context);
      },
    );
  }

  Widget _buildRecordsView(BuildContext context) {
    final processingIds = widget.billingStore
        .settlementBillsFor(tenantName: widget.tenantName)
        .where((bill) => bill.isProcessing)
        .map((bill) => bill.id)
        .toSet();
    final activeSelection = _selectedIds.intersection(processingIds);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '收款申请',
            description: '提交并跟踪银行转账、微信、支付宝等实际收款渠道的入账申请；平台确认后进入收款账单。',
            actions: [
              AccountOutlineButton(
                key: const ValueKey('receipt-apply-withdraw'),
                label: '撤销',
                icon: Icons.undo_rounded,
                onPressed: activeSelection.isEmpty
                    ? null
                    : () => _withdrawSelected(activeSelection),
              ),
              AccountPrimaryButton(
                key: const ValueKey('receipt-apply-open'),
                label: '发起申请',
                icon: Icons.currency_exchange_rounded,
                onPressed: () => setState(() => _applying = true),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          SettlementBillsPanel(
            store: widget.billingStore,
            ledgerLabel: '收款申请',
            idColumnLabel: '申请编号',
            settlementTypeLabel: '结算收款',
            includeRefunds: false,
            statuses: const {
              SettlementBillStatus.processing,
              SettlementBillStatus.cancelled,
            },
            emptyDescription: '待处理或已取消的收款申请会显示在这里。',
            tenantName: widget.tenantName,
            selectable: true,
            selectedIds: _selectedIds,
            canSelect: (_, status) => status == SettlementBillStatus.processing,
            onSelectionChanged: (ids) {
              setState(() => _selectedIds = Set<String>.of(ids));
            },
            onViewSettlement: (bill) => _showSettlementDetail(bill),
            keyPrefix: 'receipt-apply',
          ),
        ],
      ),
    );
  }

  Widget _buildApplyView(BuildContext context) {
    final theme = Theme.of(context);
    final rules = widget.billingStore.paymentRules;
    final methods = _enabledMethods(rules);
    final applications = _applicationOptions();
    final selectedApplication = applications.firstWhere(
      (application) => application.id == _selectedApplicationId,
      orElse: () => applications.first,
    );
    final available = widget.billingStore.availableReceivableAmount(
      widget.tenantName,
      selectedApplication.applicationName,
    );
    final sourceOrders = widget.billingStore.settlementOrdersFor(
      tenantName: widget.tenantName,
      applicationName: selectedApplication.applicationName,
    );
    final selectedMethod = methods.contains(_selectedMethod)
        ? _selectedMethod
        : methods.firstOrNull;
    final effectiveRule = rules.effectivePayoutRuleFor(selectedMethod ?? '');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                key: const ValueKey('receipt-apply-back'),
                tooltip: '返回收款申请',
                onPressed: () => setState(() => _applying = false),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              const Expanded(
                child: AccountPageHeader(
                  title: '申请收款',
                  description: '选择所属应用和实际收款方式，提交后由平台核对资金入账；确认成功后进入收款账单。',
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: AccountPanel(
                padding: const EdgeInsets.all(28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RuQiSelectField<String>(
                      key: const ValueKey('receipt-apply-application'),
                      value: selectedApplication.id,
                      label: '所属应用',
                      options: [
                        for (final application in applications)
                          RuQiSelectOption(
                            value: application.id,
                            label: application.selectLabel,
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedApplicationId = value;
                            _amountError = null;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _buildSettlementSourcePanel(
                      context,
                      application: selectedApplication,
                      available: available,
                      sourceOrders: sourceOrders,
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    Text(
                      '收款方式',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    if (methods.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(RuQiSpacing.md),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: const Text('当前付款策略未开放任何收款方式。'),
                      )
                    else
                      Wrap(
                        spacing: RuQiSpacing.xs,
                        runSpacing: RuQiSpacing.xs,
                        children: [
                          for (final method in methods)
                            ChoiceChip(
                              key: ValueKey('receipt-apply-method-$method'),
                              label: Text(method),
                              selected: method == selectedMethod,
                              onSelected: (_) {
                                setState(() {
                                  _selectedMethod = method;
                                  _amountError = null;
                                });
                              },
                            ),
                        ],
                      ),
                    if (selectedMethod != null) ...[
                      const SizedBox(height: RuQiSpacing.sm),
                      Text(
                        '结算周期 ${effectiveRule.payoutCycle} · '
                        '单笔最低 ¥ ${effectiveRule.minPayoutAmount} · '
                        '自动付款${effectiveRule.autoPayout ? '开启' : '关闭'}',
                        key: const ValueKey('receipt-apply-rule-summary'),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: RuQiSpacing.lg),
                    Text(
                      '申请金额',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    TextField(
                      key: const ValueKey('receipt-apply-amount'),
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) {
                        if (_amountError != null) {
                          setState(() => _amountError = null);
                        }
                      },
                      decoration: InputDecoration(
                        prefixText: '¥ ',
                        hintText: '请输入收款金额',
                        helperText: available > 0
                            ? '当前主体最多可申请 ¥ $available'
                            : '当前主体暂无可收款金额',
                        errorText: _amountError,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    Text(
                      '申请备注（选填）',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    TextField(
                      key: const ValueKey('receipt-apply-remark'),
                      controller: _remarkController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: '请输入结算周期、合同号等补充说明',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    FilledButton(
                      key: const ValueKey('receipt-apply-submit'),
                      onPressed: methods.isEmpty || available <= 0
                          ? null
                          : () => _submit(
                              selectedApplication,
                              selectedMethod,
                              available,
                            ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                      ),
                      child: const Text('提交收款申请'),
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    Text(
                      '提交后进入平台付款审核；审核通过后，本次收款会出现在收款账单中。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettlementSourcePanel(
    BuildContext context, {
    required _ReceiptApplicationOption application,
    required int available,
    required List<SettlementOrderRecord> sourceOrders,
  }) {
    final theme = Theme.of(context);
    final orderTotal = sourceOrders.fold(
      0,
      (total, order) => total + order.amount,
    );
    return Container(
      key: const ValueKey('receipt-apply-settlement-source'),
      padding: const EdgeInsets.all(RuQiSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      application.selectLabel,
                      key: const ValueKey(
                        'receipt-apply-selected-application',
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      application.isConsole
                          ? '结算主体：当前租户控制台'
                          : '结算主体：已订阅应用',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: RuQiSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '可收款金额',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '¥ $available',
                    key: const ValueKey('receipt-apply-available'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: application.isConsole
                          ? theme.colorScheme.onSurface
                          : context.accountPrimary,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.sm),
          if (sourceOrders.isNotEmpty) ...[
            Text(
              '结算依据：${sourceOrders.length} 笔已完成结算订单 · '
              '订单合计 ¥ $orderTotal',
              key: const ValueKey('receipt-apply-order-summary'),
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '订单数据：${sourceOrders.map((order) => order.id).join('、')}',
              key: const ValueKey('receipt-apply-order-ids'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '提交时将关联上述已完成结算订单数据，可用于结汇与资金核验。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ] else if (application.isConsole)
            Text(
              '可收款金额来自当前控制台余额，已扣除审核中和待付款的收款申请。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            Text(
              '该订阅应用暂无已完成结算订单，暂不可收款。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _submit(
    _ReceiptApplicationOption application,
    String? method,
    int available,
  ) async {
    if (method == null) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _amountError = '请输入正确的收款金额');
      return;
    }
    if (available <= 0) {
      setState(() => _amountError = '当前主体暂无可收款金额');
      return;
    }
    if (amount > available) {
      setState(() => _amountError = '申请金额不能超过可收款金额 ¥ $available');
      return;
    }
    try {
      final bill = widget.billingStore.requestSettlement(
        tenantName: widget.tenantName,
        amount: amount,
        method: method,
        remark: _remarkController.text,
        applicationName: application.applicationName,
        applicationId: application.id,
      );
      setState(() => _amountError = null);
      await _showSubmitted(bill);
      if (mounted) {
        _remarkController.clear();
        setState(() => _applying = false);
      }
    } on StateError catch (error) {
      setState(() => _amountError = error.message.toString());
    }
  }

  Future<void> _showSettlementDetail(SettlementBill bill) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('receipt-apply-detail-dialog-${bill.id}'),
        title: const Text('收款申请详情'),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ReceiptDetailRow(label: '申请编号', value: bill.id),
                _ReceiptDetailRow(
                  label: '所属应用',
                  value: _detailApplicationLabel(bill),
                ),
                _ReceiptDetailRow(label: '申请金额', value: '¥ ${bill.amount}'),
                _ReceiptDetailRow(label: '收款方式', value: bill.method),
                _ReceiptDetailRow(label: '结算周期', value: bill.cycle),
                _ReceiptDetailRow(label: '处理状态', value: bill.status),
                _ReceiptDetailRow(
                  label: '已完成结算订单',
                  value: bill.settlementOrderIds.isEmpty
                      ? '无'
                      : '${bill.settlementOrderIds.length} 笔',
                ),
                if (bill.settlementOrderIds.isNotEmpty)
                  _ReceiptDetailRow(
                    label: '订单数据',
                    value: bill.settlementOrderIds.join('、'),
                  ),
                _ReceiptDetailRow(label: '创建时间', value: bill.createdAt),
                _ReceiptDetailRow(
                  label: '审核时间',
                  value: bill.reviewedAt.isEmpty ? '尚未审核' : bill.reviewedAt,
                ),
                _ReceiptDetailRow(
                  label: '审核说明',
                  value: bill.reviewNote.isEmpty ? '暂无' : bill.reviewNote,
                ),
                _ReceiptDetailRow(
                  label: '申请备注',
                  value: bill.remark.isEmpty ? '未填写' : bill.remark,
                  showDivider: false,
                ),
              ],
            ),
          ),
        ),
        actions: [
          AccountPrimaryButton(
            key: ValueKey('receipt-apply-detail-close-${bill.id}'),
            label: '关闭',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _withdrawSelected(Set<String> ids) async {
    final count = ids.length;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('receipt-apply-withdraw-dialog'),
        title: const Text('撤销收款申请'),
        content: Text('确认撤销已选择的 $count 笔收款申请吗？撤销后记录将保留为“已取消”。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: const ValueKey('receipt-apply-withdraw-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确认撤销'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    try {
      final cancelledCount = widget.billingStore.cancelSettlementRequests(
        ids,
        tenantName: widget.tenantName,
      );
      setState(() => _selectedIds = <String>{});
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(content: Text('已撤销 $cancelledCount 笔收款申请')),
      );
    } on StateError catch (error) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(content: Text(error.message.toString())),
      );
    }
  }

  Future<void> _showSubmitted(SettlementBill bill) {
    final application = bill.applicationId.isEmpty
        ? bill.applicationName
        : '${bill.applicationName}（编号 ${bill.applicationId}）';
    final orderSummary = bill.settlementOrderIds.isEmpty
        ? ''
        : '\n已关联 ${bill.settlementOrderIds.length} 笔订单数据用于结算核验。';
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('receipt-apply-success-dialog'),
        title: const Text('收款申请已提交'),
        content: Text(
          '已提交 ¥ ${bill.amount} 的收款申请，收款方式 ${bill.method}，'
          '所属应用 $application，结算周期 ${bill.cycle}，'
          '申请号 ${bill.id}。$orderSummary\n'
          '平台审核通过后，记录会进入收款账单。',
        ),
        actions: [
          FilledButton(
            key: const ValueKey('receipt-apply-success-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('完成'),
          ),
        ],
      ),
    );
  }
}

String _detailApplicationLabel(SettlementBill bill) {
  if (bill.applicationId == _consoleApplicationId ||
      bill.applicationName == _consoleApplicationName ||
      bill.applicationName == '租户空间') {
    return _consoleScopeLabel;
  }
  if (bill.applicationId.isNotEmpty) {
    return '${bill.applicationName} · 编号 ${bill.applicationId}';
  }
  return bill.applicationName;
}

class _ReceiptDetailRow extends StatelessWidget {
  const _ReceiptDetailRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.sm),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
