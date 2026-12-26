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
        final promotionIncome = widget.billingStore.promotionIncomeBalance(
          widget.tenantName,
        );
        final consumed = widget.billingStore.consumedTotal(widget.tenantName);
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
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '我的余额',
                description: '查看当前账户的可用余额、充值、赠送、余额调整、消耗、开票占用、退款冻结及可退款金额。',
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
                      description: '余额会随充值、赠送、保证金、销售结算、推广收益、商业运营余额调整、消耗、开票占用、余额支付及退款冻结与到账实时更新。',
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    const Divider(height: 1),
                    _BalanceDetailRow(
                      label: '成功充值',
                      value: '¥ $recharge',
                      valueKey: const ValueKey('my-balance-detail-recharge'),
                    ),
                    _BalanceDetailRow(
                      label: '赠送余额',
                      value: '¥ $gift',
                      valueKey: const ValueKey('my-balance-detail-gift'),
                    ),
                    _BalanceDetailRow(
                      label: '保证金',
                      value: '¥ $deposit',
                      valueKey: const ValueKey('my-balance-detail-deposit'),
                    ),
                    _BalanceDetailRow(
                      label: '销售结算',
                      value: '¥ $salesSettlement',
                      valueKey: const ValueKey('my-balance-detail-sales'),
                    ),
                    _BalanceDetailRow(
                      label: '推广收益',
                      value: '¥ $promotionIncome',
                      valueKey: const ValueKey('my-balance-detail-promotion'),
                    ),
                    if (balanceAdjustment != 0)
                      _BalanceDetailRow(
                        label: '余额调整',
                        value: balanceAdjustment > 0
                            ? '+ ¥ $balanceAdjustment'
                            : '- ¥ ${balanceAdjustment.abs()}',
                        valueKey: const ValueKey(
                          'my-balance-detail-adjustment',
                        ),
                      ),
                    _BalanceDetailRow(
                      label: '已消耗金额',
                      value: '¥ $consumed',
                      valueKey: const ValueKey('my-balance-detail-consumed'),
                    ),
                    _BalanceDetailRow(
                      label: '开票占用金额',
                      value: '¥ $invoiced',
                      valueKey: const ValueKey('my-balance-detail-invoiced'),
                    ),
                    if (balancePaymentDeduction > 0)
                      _BalanceDetailRow(
                        label: '余额支付扣减',
                        value: '- ¥ $balancePaymentDeduction',
                        valueKey: const ValueKey(
                          'my-balance-detail-balance-paid',
                        ),
                      ),
                    if (balancePaymentDeduction > 0)
                      for (final entry in balancePaymentBreakdown.entries)
                        _BalanceDetailRow(
                          label: entry.key,
                          value: '- ¥ ${entry.value}',
                          valueKey: ValueKey(
                            'my-balance-detail-balance-paid-${entry.key}',
                          ),
                          indent: 20,
                        ),
                    if (reservedRefund > 0)
                      _BalanceDetailRow(
                        label: '退款冻结金额',
                        value: '- ¥ $reservedRefund',
                        valueKey: const ValueKey(
                          'my-balance-detail-refund-reserved',
                        ),
                      ),
                    if (completedRefund > 0)
                      _BalanceDetailRow(
                        label: '已退款金额',
                        value: '- ¥ $completedRefund',
                        valueKey: const ValueKey('my-balance-detail-refunded'),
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

class _BalanceDetailRow extends StatelessWidget {
  const _BalanceDetailRow({
    required this.label,
    required this.value,
    required this.valueKey,
    this.emphasized = false,
    this.indent = 0,
  });

  final String label;
  final String value;
  final Key valueKey;
  final bool emphasized;
  final double indent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RuQiSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(left: indent),
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: emphasized ? FontWeight.w600 : null,
                ),
              ),
            ),
          ),
          Text(
            value,
            key: valueKey,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: emphasized ? context.accountPrimary : null,
              fontWeight: emphasized ? FontWeight.w700 : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
