// 我的余额：查看当前租户的可用余额与余额构成。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';
import 'recharge_page.dart';

class MyBalancePage extends StatefulWidget {
  const MyBalancePage({
    super.key,
    required this.billingStore,
    this.tenantName = defaultBusinessTenantName,
  });

  final BillingInvoiceStore billingStore;
  final String tenantName;

  @override
  State<MyBalancePage> createState() => _MyBalancePageState();
}

class _MyBalancePageState extends State<MyBalancePage> {
  bool _recharging = false;

  @override
  Widget build(BuildContext context) {
    if (_recharging) {
      return RechargePage(
        billingStore: widget.billingStore,
        tenantName: widget.tenantName,
        onBack: () => setState(() => _recharging = false),
        onSubmitted: () => setState(() => _recharging = false),
      );
    }
    return ListenableBuilder(
      listenable: widget.billingStore,
      builder: (context, _) {
        final balance = widget.billingStore.accountBalance(widget.tenantName);
        final recharge = widget.billingStore.rechargeTotal(widget.tenantName);
        final gift = widget.billingStore.giftTotal(widget.tenantName);
        final deposit = widget.billingStore.depositBalance(widget.tenantName);
        final salesSettlement = widget.billingStore.salesSettlementBalance(
          widget.tenantName,
        );
        final depositBreakdown = widget.billingStore
            .balanceApplicationBreakdown(
              widget.tenantName,
              BalanceLedgerBusinessType.deposit,
              expectedTotal: deposit,
              direction: BalanceLedgerDirection.income,
            );
        final salesSettlementBreakdown = widget.billingStore
            .balanceApplicationBreakdown(
              widget.tenantName,
              BalanceLedgerBusinessType.salesSettlement,
              expectedTotal: salesSettlement,
              direction: BalanceLedgerDirection.income,
            );
        final promotionIncome = widget.billingStore.promotionIncomeBalance(
          widget.tenantName,
        );
        final invoiced = widget.billingStore.invoicedTotal(widget.tenantName);
        final refundable = widget.billingStore.refundableAmount(
          widget.tenantName,
        );
        final balancePaymentDeduction = widget.billingStore.balanceDeduction(
          widget.tenantName,
        );
        final balancePaymentBreakdown = widget.billingStore
            .balancePaymentBreakdown(widget.tenantName);
        final reservedRefund = widget.billingStore.reservedRefundAmount(
          widget.tenantName,
        );
        final completedRefund = widget.billingStore.completedRefundTotal(
          widget.tenantName,
        );
        final balanceAdjustment = widget.billingStore.balanceAdjustmentTotal(
          widget.tenantName,
        );
        final balanceAdjustmentBreakdown = widget.billingStore
            .balanceAdjustmentBreakdown(widget.tenantName);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '我的余额',
                description: '查看当前账户的可用余额、充值、赠送、余额调整、开票占用、退款冻结及可退款金额。',
                actions: [
                  AccountPrimaryButton(
                    key: const ValueKey('my-balance-recharge-open'),
                    label: '充值',
                    icon: Icons.add_card_outlined,
                    onPressed: () => setState(() => _recharging = true),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  _BalanceMetricCard(
                    label: '当前可用余额',
                    value: '¥ $balance',
                    valueKey: const ValueKey('my-balance-amount'),
                    note: '充值 + 赠送 + 其他收入 + 余额调整 - 消耗 - 开票占用 - 余额支付 - 退款',
                    highlight: true,
                  ),
                  _BalanceMetricCard(
                    label: '累计充值',
                    value: '¥ $recharge',
                    valueKey: const ValueKey('my-balance-recharge'),
                    note: '成功充值账单合计',
                  ),
                  _BalanceMetricCard(
                    label: '赠送余额',
                    value: '¥ $gift',
                    valueKey: const ValueKey('my-balance-gift'),
                    note: '活动与邀请赠送合计',
                  ),
                  _BalanceMetricCard(
                    label: '可退款金额',
                    value: '¥ $refundable',
                    valueKey: const ValueKey('my-balance-refundable'),
                    note: '未消耗且未开票余额',
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AccountSectionTitle(
                      title: '余额构成',
                      description: '余额会随充值、赠送、保证金、销售结算、推广收益、余额调整、开票占用、余额支付及退款实时更新；订阅应用费用按应用展示，充值等租户级费用显示为控制台（不属于任何应用）。',
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    const Divider(height: 1),
                    const _BalanceCompositionHeader(),
                    const Divider(height: 1),
                    _buildBalanceDetailRow(
                      label: '成功充值',
                      amount: recharge,
                      keyPrefix: 'my-balance-detail-recharge',
                    ),
                    _buildBalanceDetailRow(
                      label: '赠送余额',
                      amount: gift,
                      keyPrefix: 'my-balance-detail-gift',
                    ),
                    _buildBalanceDetailRow(
                      label: '保证金',
                      amount: deposit,
                      keyPrefix: 'my-balance-detail-deposit',
                      breakdown: depositBreakdown,
                    ),
                    _buildBalanceDetailRow(
                      label: '销售结算',
                      amount: salesSettlement,
                      keyPrefix: 'my-balance-detail-sales',
                      breakdown: salesSettlementBreakdown,
                    ),
                    _buildBalanceDetailRow(
                      label: '推广收益',
                      amount: promotionIncome,
                      keyPrefix: 'my-balance-detail-promotion',
                    ),
                    _buildBalanceDetailRow(
                      label: '余额调整',
                      amount: balanceAdjustment,
                      keyPrefix: 'my-balance-detail-adjustment',
                      breakdown: balanceAdjustmentBreakdown,
                      signed: true,
                    ),
                    _buildBalanceDetailRow(
                      label: '开票占用金额',
                      amount: invoiced,
                      keyPrefix: 'my-balance-detail-invoiced',
                    ),
                    if (balancePaymentDeduction > 0)
                      _buildBalanceDetailRow(
                        label: '余额支付扣减',
                        amount: balancePaymentDeduction,
                        keyPrefix: 'my-balance-detail-balance-paid',
                        breakdown: balancePaymentBreakdown,
                        negative: true,
                      ),
                    if (reservedRefund > 0)
                      _buildBalanceDetailRow(
                        label: '退款冻结金额',
                        amount: reservedRefund,
                        keyPrefix: 'my-balance-detail-refund-reserved',
                        negative: true,
                      ),
                    if (completedRefund > 0)
                      _buildBalanceDetailRow(
                        label: '已退款金额',
                        amount: completedRefund,
                        keyPrefix: 'my-balance-detail-refunded',
                        negative: true,
                      ),
                    const Divider(height: 1),
                    _BalanceDetailRow(
                      label: '当前可用余额',
                      value: '¥ $balance',
                      valueKey: const ValueKey('my-balance-detail-total'),
                      emphasized: true,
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
}

Widget _buildBalanceDetailRow({
  required String label,
  required int amount,
  required String keyPrefix,
  Map<String, int> breakdown = const {},
  bool negative = false,
  bool signed = false,
}) {
  final entries = breakdown.entries
      .where((entry) => entry.value != 0)
      .toList(growable: false);
  final effectiveEntries = entries.isEmpty
      ? <MapEntry<String, int>>[MapEntry('租户空间', amount.abs())]
      : entries;
  final value = signed
      ? _formatSignedBalance(amount)
      : negative
      ? '- ¥ ${amount.abs()}'
      : '¥ $amount';
  final showShareAmounts = effectiveEntries.length > 1;
  return _BalanceDetailRow(
    label: label,
    value: value,
    valueKey: ValueKey(keyPrefix),
    applications: [
      for (final entry in effectiveEntries)
        _BalanceApplicationShare(
          name: _displayApplicationName(entry.key),
          code: _applicationNumber(entry.key),
          note: _applicationScopeNote(entry.key),
          amount: showShareAmounts
              ? signed
                    ? _formatSignedBalance(entry.value)
                    : negative
                    ? '- ¥ ${entry.value.abs()}'
                    : '¥ ${entry.value}'
              : null,
          amountKey: showShareAmounts
              ? ValueKey('$keyPrefix-${entry.key}')
              : null,
        ),
    ],
  );
}

String _displayApplicationName(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty || normalized == '租户空间') {
    return '控制台';
  }
  return normalized;
}

String? _applicationNumber(String value) {
  final name = _displayApplicationName(value);
  for (final application in consoleCredentialApplications) {
    if (application.name == name) return application.id;
  }
  return null;
}

String _applicationScopeNote(String value) {
  final normalized = value.trim();
  if (normalized.isEmpty || normalized == '租户空间') {
    return '不属于任何应用';
  }
  return '订阅应用';
}

String _formatSignedBalance(int amount) {
  if (amount > 0) return '+ ¥ $amount';
  if (amount < 0) return '- ¥ ${amount.abs()}';
  return '¥ 0';
}

class _BalanceMetricCard extends StatelessWidget {
  const _BalanceMetricCard({
    required this.label,
    required this.value,
    required this.valueKey,
    required this.note,
    this.highlight = false,
  });

  final String label;
  final String value;
  final Key valueKey;
  final String note;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 210,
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
              key: valueKey,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: highlight ? context.accountPrimary : null,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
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

class _BalanceCompositionHeader extends StatelessWidget {
  const _BalanceCompositionHeader();

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelSmall?.copyWith(
      color: accountMuted(context),
      fontWeight: FontWeight.w600,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RuQiSpacing.sm),
      child: Row(
        children: [
          Expanded(flex: 2, child: Text('项目', style: style)),
          Expanded(flex: 4, child: Text('所属应用', style: style)),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('金额', style: style),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceDetailRow extends StatelessWidget {
  const _BalanceDetailRow({
    required this.label,
    required this.value,
    required this.valueKey,
    this.applications = const [],
    this.emphasized = false,
  });

  final String label;
  final String value;
  final Key valueKey;
  final List<_BalanceApplicationShare> applications;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RuQiSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: emphasized ? FontWeight.w600 : null,
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: _buildApplication(context, theme),
          ),
          Expanded(
            flex: 2,
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                key: valueKey,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: emphasized ? context.accountPrimary : null,
                  fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplication(BuildContext context, ThemeData theme) {
    if (applications.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        for (final application in applications)
          _buildApplicationChip(context, theme, application),
      ],
    );
  }

  Widget _buildApplicationChip(
    BuildContext context,
    ThemeData theme,
    _BalanceApplicationShare application,
  ) {
    final isTenantConsole = application.name == '控制台';
    final accent = isTenantConsole
        ? accountMuted(context)
        : context.accountPrimary;
    final noteStyle = theme.textTheme.labelSmall?.copyWith(
      color: accountMuted(context),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isTenantConsole ? 0.10 : 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Wrap(
        spacing: 6,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            application.name,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (application.code != null) ...[
            Text('·', style: noteStyle),
            Text(
              '编号 ${application.code}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (application.amount != null)
            Text(
              application.amount!,
              key: application.amountKey,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          if (application.note.isNotEmpty) ...[
            Text('·', style: noteStyle),
            Text(application.note, style: noteStyle),
          ],
        ],
      ),
    );
  }
}

class _BalanceApplicationShare {
  const _BalanceApplicationShare({
    required this.name,
    required this.note,
    this.code,
    this.amount,
    this.amountKey,
  });

  final String name;
  final String note;
  final String? code;
  final String? amount;
  final Key? amountKey;
}
