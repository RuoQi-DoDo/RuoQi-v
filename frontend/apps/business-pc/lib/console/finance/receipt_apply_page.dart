// 收款申请：租户按平台付款策略提交收款申请，审核通过后进入收款账单。
import 'package:flutter/services.dart';
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

const _payoutMethods = ['银行转账', '微信', '支付宝'];

class ReceiptApplyPage extends StatefulWidget {
  const ReceiptApplyPage({
    super.key,
    required this.billingStore,
    this.tenantName = defaultBusinessTenantName,
    this.initialApply = false,
  });

  final BillingInvoiceStore billingStore;
  final String tenantName;
  final bool initialApply;

  @override
  State<ReceiptApplyPage> createState() => _ReceiptApplyPageState();
}

class _ReceiptApplyPageState extends State<ReceiptApplyPage> {
  final _amountController = TextEditingController(text: '500');
  final _remarkController = TextEditingController();
  String? _selectedMethod;
  String? _amountError;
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '收款申请',
            description: '查看当前账户的收款申请记录与平台处理进度，支持筛选与导出。',
            actions: [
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
                  description: '按平台付款策略提交收款申请；审核通过后会进入收款账单。',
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
                      onPressed: methods.isEmpty
                          ? null
                          : () => _submit(selectedMethod),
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

  Future<void> _submit(String? method) async {
    if (method == null) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _amountError = '请输入正确的收款金额');
      return;
    }
    try {
      final bill = widget.billingStore.requestSettlement(
        tenantName: widget.tenantName,
        amount: amount,
        method: method,
        remark: _remarkController.text,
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

  Future<void> _showSubmitted(SettlementBill bill) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('receipt-apply-success-dialog'),
        title: const Text('收款申请已提交'),
        content: Text(
          '已提交 ¥ ${bill.amount} 的收款申请，收款方式 ${bill.method}，'
          '结算周期 ${bill.cycle}，申请号 ${bill.id}。\n'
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
