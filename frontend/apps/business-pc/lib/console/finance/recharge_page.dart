// 支付申请：当前租户在线付款或提交对公汇款收款确认。
import 'package:flutter/services.dart';
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

const _presetAmounts = [10, 20, 50, 100, 300, 500];
const _paymentApplyKinds = {
  RechargeBillKind.recharge,
  RechargeBillKind.subscription,
  RechargeBillKind.deposit,
};
const _paymentApplyStatuses = {
  RechargeBillStatus.pending,
  RechargeBillStatus.payable,
  RechargeBillStatus.cancelled,
};
const _batchPaymentMethodOrder = ['微信', '支付宝', '对公转账'];
const _demoSmsCode = '123456';
const _maskedAccount = '139******28';
const _bankInfo =
    '收款户名：若启科技有限公司\n'
    '开户银行：招商银行深圳分行\n'
    '收款账号：7559 0123 4567 8821\n'
    '汇款附言：请填写当前租户名称';

enum _RechargeMode { online, corporate }

class _RechargeMethod {
  const _RechargeMethod({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
  });

  final String value;
  final String label;
  final IconData icon;
  final Color color;
}

const _onlineMethods = [
  _RechargeMethod(
    value: '支付宝',
    label: '支付宝',
    icon: Icons.account_balance_wallet_rounded,
    color: Color(0xFF1677FF),
  ),
  _RechargeMethod(
    value: '微信',
    label: '微信支付',
    icon: Icons.chat_bubble_rounded,
    color: Color(0xFF07C160),
  ),
];

/// 支付申请：当前租户的待支付及历史申请记录。
class PaymentApplyPage extends StatefulWidget {
  const PaymentApplyPage({
    super.key,
    required this.billingStore,
    this.tenantName = defaultBusinessTenantName,
  });

  final BillingInvoiceStore billingStore;
  final String tenantName;

  @override
  State<PaymentApplyPage> createState() => _PaymentApplyPageState();
}

class _PaymentApplyPageState extends State<PaymentApplyPage> {
  Set<String> _selectedIds = <String>{};

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.billingStore,
      builder: (context, _) {
        final payableBills = widget.billingStore
            .billsFor(tenantName: widget.tenantName)
            .where(
              (bill) =>
                  bill.status == RechargeBillStatus.payable &&
                  _paymentApplyKinds.contains(bill.kind),
            )
            .toList(growable: false);
        final payableIds = {for (final bill in payableBills) bill.id};
        final activeSelection = _selectedIds.intersection(payableIds);
        final selectedAmount = payableBills
            .where((bill) => activeSelection.contains(bill.id))
            .fold(0, (total, bill) => total + bill.amount);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '支付申请',
                description: '管理充值、订阅、保证金等待支付订单；确认后通过微信、支付宝、银行卡等实际支付渠道完成资金扣款。',
                actions: [
                  AccountPrimaryButton(
                    key: const ValueKey('payment-apply-batch-pay'),
                    label: '付款',
                    icon: Icons.payments_outlined,
                    onPressed: activeSelection.isEmpty
                        ? null
                        : () => _paySelected(activeSelection, selectedAmount),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              BillingLedgerPanel(
                store: widget.billingStore,
                tenantName: widget.tenantName,
                kinds: _paymentApplyKinds,
                statuses: _paymentApplyStatuses,
                idColumnLabel: '申请编号',
                shortTypeLabels: true,
                ledgerLabel: '支付申请',
                emptyTitle: '暂无支付申请',
                emptyDescription: '待付款或已取消的支付申请会显示在这里。',
                selectable: true,
                selectedIds: _selectedIds,
                canSelect: (bill) => bill.status == RechargeBillStatus.payable,
                onSelectionChanged: (ids) {
                  setState(() => _selectedIds = Set<String>.of(ids));
                },
                keyPrefix: 'payment-apply',
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _paySelected(Set<String> ids, int totalAmount) async {
    final count = ids.length;
    final paymentMethod = await _showPaymentMethodDialog(
      count: count,
      totalAmount: totalAmount,
    );
    if (paymentMethod == null || !mounted) return;
    if (paymentMethod == '余额支付') {
      final available = widget.billingStore.accountBalance(widget.tenantName);
      if (available < totalAmount) {
        final messenger = ScaffoldMessenger.maybeOf(context);
        messenger?.showSnackBar(
          SnackBar(
            content: Text('账户可用余额不足，需支付 ¥ $totalAmount，当前可用 ¥ $available'),
          ),
        );
        return;
      }
      final verified = await _showPhoneVerificationDialog();
      if (verified != true || !mounted) return;
    }
    try {
      final paidCount = widget.billingStore.payPayableBills(
        ids,
        paymentMethod: paymentMethod,
      );
      setState(() => _selectedIds = <String>{});
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(
          content: Text('已通过$paymentMethod发起 $paidCount 笔付款，合计 ¥ $totalAmount'),
        ),
      );
    } on StateError catch (error) {
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger?.showSnackBar(
        SnackBar(content: Text(error.message.toString())),
      );
    }
  }

  List<String> _availablePaymentMethods() {
    final rules = widget.billingStore.paymentRules;
    return [
      '余额支付',
      for (final method in _batchPaymentMethodOrder)
        if (rules.enabledMethods.contains(method)) method,
    ];
  }

  Future<String?> _showPaymentMethodDialog({
    required int count,
    required int totalAmount,
  }) {
    final methods = _availablePaymentMethods();
    var selected = methods.first;
    return showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          key: const ValueKey('payment-apply-method-dialog'),
          title: const Text('选择付款方式'),
          content: SizedBox(
            width: 460,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '已选择 $count 笔申请，合计 ¥ $totalAmount。'
                  '付款成功后，记录将从支付申请移入支付账单。',
                ),
                const SizedBox(height: RuQiSpacing.lg),
                Wrap(
                  spacing: RuQiSpacing.xs,
                  runSpacing: RuQiSpacing.xs,
                  children: [
                    for (final method in methods)
                      ChoiceChip(
                        key: ValueKey('payment-apply-method-$method'),
                        label: Text(method),
                        selected: selected == method,
                        onSelected: (_) {
                          setDialogState(() => selected = method);
                        },
                      ),
                  ],
                ),
                if (selected == '余额支付') ...[
                  const SizedBox(height: RuQiSpacing.sm),
                  Text(
                    '余额支付需要完成手机验证码验证。',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('取消'),
            ),
            FilledButton(
              key: const ValueKey('payment-apply-method-confirm'),
              onPressed: () => Navigator.of(dialogContext).pop(selected),
              child: Text(selected == '余额支付' ? '下一步' : '确认付款'),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showPhoneVerificationDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (_) => const _PhoneVerificationDialog(),
    );
  }
}

class _PhoneVerificationDialog extends StatefulWidget {
  const _PhoneVerificationDialog();

  @override
  State<_PhoneVerificationDialog> createState() =>
      _PhoneVerificationDialogState();
}

class _PhoneVerificationDialogState extends State<_PhoneVerificationDialog> {
  final _controller = TextEditingController();
  bool _codeSent = false;
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const ValueKey('payment-apply-phone-dialog'),
      title: const Text('手机验证'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('为保障账户安全，余额支付前需验证绑定手机 $_maskedAccount。'),
            const SizedBox(height: RuQiSpacing.md),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('payment-apply-phone-code'),
                    controller: _controller,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: (_) {
                      if (_errorText != null) {
                        setState(() => _errorText = null);
                      }
                    },
                    decoration: InputDecoration(
                      hintText: '请输入 6 位验证码',
                      errorText: _errorText,
                    ),
                  ),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                TextButton(
                  key: const ValueKey('payment-apply-send-code'),
                  onPressed: () {
                    setState(() {
                      _codeSent = true;
                      _errorText = null;
                    });
                  },
                  child: Text(_codeSent ? '重新获取' : '获取验证码'),
                ),
              ],
            ),
            if (_codeSent) ...[
              const SizedBox(height: RuQiSpacing.xs),
              Text(
                '验证码已发送，演示验证码：$_demoSmsCode',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('payment-apply-verify-pay'),
          onPressed: () {
            if (!_codeSent) {
              setState(() => _errorText = '请先获取验证码');
              return;
            }
            if (_controller.text.trim() != _demoSmsCode) {
              setState(() => _errorText = '验证码不正确');
              return;
            }
            Navigator.of(context).pop(true);
          },
          child: const Text('验证并付款'),
        ),
      ],
    );
  }
}

class RechargePage extends StatefulWidget {
  const RechargePage({
    super.key,
    required this.billingStore,
    this.tenantName = defaultBusinessTenantName,
    this.onBack,
    this.onSubmitted,
  });

  final BillingInvoiceStore billingStore;
  final String tenantName;
  final VoidCallback? onBack;
  final VoidCallback? onSubmitted;

  @override
  State<RechargePage> createState() => _RechargePageState();
}

class _RechargePageState extends State<RechargePage> {
  final _customAmountController = TextEditingController();
  final _payerNameController = TextEditingController();
  final _bankSerialController = TextEditingController();
  final _transferRemarkController = TextEditingController();

  _RechargeMode _mode = _RechargeMode.online;
  int? _selectedPreset;
  bool _customSelected = false;
  String? _selectedMethod;
  String? _customError;
  String? _payerNameError;
  String? _bankSerialError;

  @override
  void initState() {
    super.initState();
    final rules = widget.billingStore.paymentRules;
    final methods = _enabledMethods(rules);
    final initialRule = rules.effectiveCollectionRuleFor(
      methods.firstOrNull?.value ?? '',
    );
    _selectedPreset = _presetAmounts.firstWhere(
      (amount) =>
          amount >= initialRule.minRechargeAmount &&
          amount <= initialRule.maxRechargeAmount,
      orElse: () => _presetAmounts.first,
    );
    _selectedMethod = methods.isEmpty ? null : methods.first.value;
  }

  @override
  void dispose() {
    _customAmountController.dispose();
    _payerNameController.dispose();
    _bankSerialController.dispose();
    _transferRemarkController.dispose();
    super.dispose();
  }

  List<_RechargeMethod> _enabledMethods(PaymentRuleConfig rules) {
    return [
      for (final method in _onlineMethods)
        if (rules.enabledMethods.contains(method.value)) method,
    ];
  }

  int? get _selectedAmount {
    if (_customSelected) {
      return int.tryParse(_customAmountController.text.trim());
    }
    return _selectedPreset;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.billingStore,
      builder: (context, _) => _buildFormView(context),
    );
  }

  Widget _buildFormView(BuildContext context) {
    final theme = Theme.of(context);
    final rules = widget.billingStore.paymentRules;
    final methods = _enabledMethods(rules);
    final selectedMethod =
        methods.any((method) => method.value == _selectedMethod)
        ? _selectedMethod
        : methods.firstOrNull?.value;
    final collectionRule = _mode == _RechargeMode.corporate
        ? rules.effectiveCollectionRuleFor('对公转账')
        : rules.effectiveCollectionRuleFor(selectedMethod ?? '');
    final bankTransferEnabled = rules.enabledMethods.contains('对公转账');
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.onBack != null) ...[
                IconButton(
                  key: const ValueKey('recharge-back'),
                  tooltip: '返回我的余额',
                  onPressed: widget.onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: RuQiSpacing.xs),
              ],
              const Expanded(
                child: AccountPageHeader(
                  title: '充值',
                  description: '选择微信、支付宝或对公汇款等实际支付渠道完成充值；在线支付即时到账，对公汇款经平台确认后入账。',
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
                    RuQiSegmentedTabs<_RechargeMode>(
                      items: const [
                        (_RechargeMode.online, '在线充值'),
                        (_RechargeMode.corporate, '对公汇款'),
                      ],
                      selected: _mode,
                      onChanged: (value) => setState(() => _mode = value),
                      itemKey: (value) =>
                          ValueKey('recharge-tab-${value.name}'),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    _buildAmountSection(context, rules, collectionRule),
                    const SizedBox(height: RuQiSpacing.lg),
                    if (_mode == _RechargeMode.online)
                      _buildOnlineSection(context, methods, selectedMethod)
                    else
                      _buildCorporateSection(
                        context,
                        enabled: bankTransferEnabled,
                      ),
                    const SizedBox(height: RuQiSpacing.lg),
                    if (_mode == _RechargeMode.online)
                      FilledButton(
                        key: const ValueKey('recharge-submit'),
                        onPressed: methods.isEmpty
                            ? null
                            : () => _submitRecharge(
                                rules,
                                methods,
                                selectedMethod,
                              ),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        child: const Text('去支付'),
                      )
                    else
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('recharge-copy-bank'),
                              onPressed: _copyBankInfo,
                              icon: const Icon(Icons.copy_rounded, size: 16),
                              label: const Text('复制收款信息'),
                            ),
                          ),
                          const SizedBox(width: RuQiSpacing.xs),
                          Expanded(
                            child: FilledButton(
                              key: const ValueKey('recharge-transfer-submit'),
                              onPressed: bankTransferEnabled
                                  ? () => _submitBankTransfer(rules)
                                  : null,
                              child: const Text('提交收款确认'),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: RuQiSpacing.md),
                    Center(
                      child: Text(
                        '金额将充入当前账户（$_maskedAccount）',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _mutedColor(theme),
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.xl),
                    _buildTips(context),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountSection(
    BuildContext context,
    PaymentRuleConfig rules,
    CollectionMethodRuleConfig effectiveRule,
  ) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('充值金额', style: labelStyle),
        const SizedBox(height: RuQiSpacing.sm),
        Wrap(
          spacing: RuQiSpacing.xs,
          runSpacing: RuQiSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final amount in _presetAmounts)
              ChoiceChip(
                key: ValueKey('recharge-amount-$amount'),
                label: Text('¥$amount'),
                showCheckmark: false,
                selected: !_customSelected && _selectedPreset == amount,
                onSelected:
                    amount >= effectiveRule.minRechargeAmount &&
                        amount <= effectiveRule.maxRechargeAmount
                    ? (_) {
                        setState(() {
                          _customSelected = false;
                          _selectedPreset = amount;
                          _customError = null;
                        });
                      }
                    : null,
              ),
            ChoiceChip(
              key: const ValueKey('recharge-amount-custom'),
              label: const Text('自定义'),
              showCheckmark: false,
              selected: _customSelected,
              onSelected: (_) {
                setState(() {
                  _customSelected = true;
                  _selectedPreset = null;
                  _customError = null;
                });
              },
            ),
            TextButton(
              key: const ValueKey('recharge-view-price'),
              onPressed: () => _showPriceDialog(rules),
              child: const Text('查看价格'),
            ),
          ],
        ),
        if (_customSelected) ...[
          const SizedBox(height: RuQiSpacing.sm),
          SizedBox(
            width: 260,
            child: TextField(
              key: const ValueKey('recharge-custom-amount'),
              controller: _customAmountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) {
                if (_customError != null) {
                  setState(() => _customError = null);
                }
              },
              decoration: InputDecoration(
                prefixText: '¥ ',
                hintText: '请输入充值金额',
                errorText: _customError,
              ),
            ),
          ),
        ],
        const SizedBox(height: RuQiSpacing.xs),
        Text(
          '单笔充值限额 ¥${effectiveRule.minRechargeAmount} - '
          '¥${effectiveRule.maxRechargeAmount}',
          style: theme.textTheme.bodySmall?.copyWith(color: _mutedColor(theme)),
        ),
      ],
    );
  }

  Widget _buildOnlineSection(
    BuildContext context,
    List<_RechargeMethod> methods,
    String? selectedMethod,
  ) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '支付方式',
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
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: const Text('当前收款策略未开放在线支付方式，请选择对公汇款。'),
          )
        else
          for (final method in methods)
            Padding(
              padding: const EdgeInsets.only(bottom: RuQiSpacing.xs),
              child: _RechargeMethodCard(
                key: ValueKey('recharge-method-${method.value}'),
                method: method,
                selected: method.value == selectedMethod,
                onTap: () => setState(() {
                  _selectedMethod = method.value;
                }),
              ),
            ),
      ],
    );
  }

  Widget _buildCorporateSection(BuildContext context, {required bool enabled}) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '对公汇款信息',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        if (!enabled) ...[
          Container(
            padding: const EdgeInsets.all(RuQiSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: theme.colorScheme.outlineVariant),
            ),
            child: const Text('当前收款策略未开放对公转账。'),
          ),
          const SizedBox(height: RuQiSpacing.md),
        ],
        Container(
          padding: const EdgeInsets.all(RuQiSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _BankInfoRow(label: '收款户名', value: '若启科技有限公司'),
              const Divider(height: 24),
              _BankInfoRow(label: '开户银行', value: '招商银行深圳分行'),
              const Divider(height: 24),
              _BankInfoRow(label: '收款账号', value: '7559 0123 4567 8821'),
              const SizedBox(height: RuQiSpacing.sm),
              Text(
                '请使用企业对公账户汇款，并在附言中填写租户名称；到账后由运营确认并生成支付账单。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _mutedColor(theme),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        Text(
          '汇款信息',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        TextField(
          key: const ValueKey('recharge-transfer-payer'),
          controller: _payerNameController,
          onChanged: (_) {
            if (_payerNameError != null) {
              setState(() => _payerNameError = null);
            }
          },
          decoration: InputDecoration(
            labelText: '付款户名',
            hintText: '请输入企业网银付款户名',
            errorText: _payerNameError,
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        TextField(
          key: const ValueKey('recharge-transfer-serial'),
          controller: _bankSerialController,
          onChanged: (_) {
            if (_bankSerialError != null) {
              setState(() => _bankSerialError = null);
            }
          },
          decoration: InputDecoration(
            labelText: '银行流水号',
            hintText: '请输入银行回单流水号',
            errorText: _bankSerialError,
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        TextField(
          key: const ValueKey('recharge-transfer-remark'),
          controller: _transferRemarkController,
          decoration: const InputDecoration(
            labelText: '汇款附言（选填）',
            hintText: '请输入汇款附言或备注',
          ),
        ),
      ],
    );
  }

  Widget _buildTips(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: _mutedColor(theme),
      height: 1.6,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '提示',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text('1. 充值金额仅用于调用 API 服务，网页版及 App 对话免费使用，无需充值。', style: style),
        Text('2. 充值后可以前往支付账单页面查看记录并申请开票。', style: style),
      ],
    );
  }

  Future<void> _submitRecharge(
    PaymentRuleConfig rules,
    List<_RechargeMethod> methods,
    String? selectedMethod,
  ) async {
    final amount = _selectedAmount;
    if (selectedMethod == null) {
      _showMessage('请选择支付方式');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _customError = '请输入充值金额');
      return;
    }
    final effectiveRule = rules.effectiveCollectionRuleFor(selectedMethod);
    if (amount < effectiveRule.minRechargeAmount ||
        amount > effectiveRule.maxRechargeAmount) {
      final message =
          '单笔充值金额需在 '
          '¥${effectiveRule.minRechargeAmount} - '
          '¥${effectiveRule.maxRechargeAmount} 之间';
      if (_customSelected) {
        setState(() => _customError = message);
      } else {
        _showMessage(message);
      }
      return;
    }
    final method = methods.firstWhere((item) => item.value == selectedMethod);
    try {
      final bill = widget.billingStore.submitRecharge(
        tenantName: widget.tenantName,
        amount: amount,
        method: selectedMethod,
      );
      await _showSuccess(bill, method.label);
      if (mounted) {
        widget.onSubmitted?.call();
      }
    } on StateError catch (error) {
      _showMessage(error.message.toString());
    }
  }

  Future<void> _submitBankTransfer(PaymentRuleConfig rules) async {
    final amount = _selectedAmount;
    final effectiveRule = rules.effectiveCollectionRuleFor('对公转账');
    final payerName = _payerNameController.text.trim();
    final bankSerial = _bankSerialController.text.trim();
    String? amountError;
    if (amount == null || amount <= 0) {
      amountError = '请输入充值金额';
    } else if (amount < effectiveRule.minRechargeAmount ||
        amount > effectiveRule.maxRechargeAmount) {
      amountError =
          '单笔充值金额需在 '
          '¥${effectiveRule.minRechargeAmount} - '
          '¥${effectiveRule.maxRechargeAmount} 之间';
    }
    setState(() {
      if (_customSelected && amountError != null) {
        _customError = amountError;
      }
      _payerNameError = payerName.isEmpty ? '请输入付款户名' : null;
      _bankSerialError = bankSerial.isEmpty ? '请输入银行流水号' : null;
    });
    if (amountError != null) {
      if (!_customSelected) _showMessage(amountError);
      return;
    }
    if (_payerNameError != null || _bankSerialError != null) return;
    try {
      final bill = widget.billingStore.submitBankTransfer(
        tenantName: widget.tenantName,
        amount: amount!,
        payerName: payerName,
        bankSerial: bankSerial,
        remark: _transferRemarkController.text,
      );
      await _showTransferSubmitted(bill);
      if (mounted) {
        _payerNameController.clear();
        _bankSerialController.clear();
        _transferRemarkController.clear();
        widget.onSubmitted?.call();
      }
    } on ArgumentError catch (error) {
      _showMessage(error.message?.toString() ?? '请完善汇款信息');
    } on StateError catch (error) {
      _showMessage(error.message.toString());
    }
  }

  Future<void> _showSuccess(RechargeBill bill, String methodLabel) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('recharge-success-dialog'),
        title: const Text('充值成功'),
        content: Text(
          '已通过$methodLabel充值 ¥ ${bill.amount}，订单号 ${bill.id}，'
          '金额已计入当前账户余额。',
        ),
        actions: [
          FilledButton(
            key: const ValueKey('recharge-success-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('完成'),
          ),
        ],
      ),
    );
  }

  Future<void> _showTransferSubmitted(RechargeBill bill) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('recharge-transfer-success-dialog'),
        title: const Text('收款确认已提交'),
        content: Text(
          '已提交对公转账 ¥ ${bill.amount}，银行流水号 ${bill.bankSerial}，'
          '订单号 ${bill.id}。财务确认到账后将计入当前账户余额。',
        ),
        actions: [
          FilledButton(
            key: const ValueKey('recharge-transfer-success-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('完成'),
          ),
        ],
      ),
    );
  }

  Future<void> _showPriceDialog(PaymentRuleConfig rules) {
    final method = _mode == _RechargeMode.corporate ? '对公转账' : _selectedMethod;
    final effectiveRule = method == null
        ? rules.effectiveCollectionRuleFor('')
        : rules.effectiveCollectionRuleFor(method);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('recharge-price-dialog'),
        title: const Text('充值价格说明'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            '充值完成后按实际到账金额计入账户余额。\n'
            '${method == null ? '当前' : '$method '}单笔充值限额：'
            '¥${effectiveRule.minRechargeAmount} - '
            '¥${effectiveRule.maxRechargeAmount}。\n'
            '在线支付方式：${_enabledMethods(rules).map((item) => item.label).join('、')}。',
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('recharge-price-close'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  Future<void> _copyBankInfo() async {
    await Clipboard.setData(const ClipboardData(text: _bankInfo));
    if (!mounted) return;
    _showMessage('收款信息已复制');
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RechargeMethodCard extends StatelessWidget {
  const _RechargeMethodCard({
    super.key,
    required this.method,
    required this.selected,
    required this.onTap,
  });

  final _RechargeMethod method;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primary.withValues(alpha: 0.05)
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: RuQiMotion.resolve(context, RuQiMotion.fast),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: method.color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(method.icon, color: method.color, size: 20),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Text(
                  method.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (selected)
                Icon(
                  Icons.check_circle_rounded,
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BankInfoRow extends StatelessWidget {
  const _BankInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 88,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _mutedColor(theme),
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
    );
  }
}

Color _mutedColor(ThemeData theme) {
  return theme.extension<RuQiThemeExtension>()?.inkMuted ??
      theme.colorScheme.onSurfaceVariant;
}
