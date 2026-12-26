import 'dart:math' as math;

import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// 客户余额（运营后台）——查看全部租户的账户余额与构成。
class BalancePage extends StatelessWidget {
  const BalancePage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户余额')),
      body: BalanceBody(store: store),
    );
  }
}

class BalanceBody extends StatefulWidget {
  const BalanceBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<BalanceBody> createState() => _BalanceBodyState();
}

class _BalanceBodyState extends State<BalanceBody> {
  final _searchController = TextEditingController();
  String _query = '';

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
        final allTenants = billingStore.tenantNames;
        final keyword = _query.trim().toLowerCase();
        final tenants = [
          for (final tenant in allTenants)
            if (keyword.isEmpty || tenant.toLowerCase().contains(keyword))
              tenant,
        ];
        final totalBalance = allTenants.fold(
          0,
          (total, tenant) => total + billingStore.accountBalance(tenant),
        );
        final totalRecharge = allTenants.fold(
          0,
          (total, tenant) => total + billingStore.rechargeTotal(tenant),
        );
        final totalGift = allTenants.fold(
          0,
          (total, tenant) => total + billingStore.giftTotal(tenant),
        );
        final totalRefundable = allTenants.fold(
          0,
          (total, tenant) => total + billingStore.refundableAmount(tenant),
        );
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '客户余额',
                description: '查看全部租户的账户余额、充值、赠送、保证金、销售结算、推广收益、余额调整、消耗、开票占用、余额支付扣减、退款冻结与已退款金额。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '账户总余额',
                    value: '¥ $totalBalance',
                    note: '全部租户当前可用余额',
                    highlight: totalBalance > 0,
                  ),
                  ReviewMetricCard(
                    label: '累计充值',
                    value: '¥ $totalRecharge',
                    note: '成功充值账单合计',
                  ),
                  ReviewMetricCard(
                    label: '赠送余额',
                    value: '¥ $totalGift',
                    note: '活动与邀请赠送合计',
                  ),
                  ReviewMetricCard(
                    label: '可退款金额',
                    value: '¥ $totalRefundable',
                    note: '未消耗且未开票余额',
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
                            title: '客户余额',
                            description:
                                '筛选结果 ${tenants.length} 个客户 · 共 '
                                '${allTenants.length} 个客户',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('balance-search'),
                            hintText: '搜索租户名称',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (tenants.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.account_balance_wallet_outlined,
                        title: '暂无符合条件的客户余额',
                        description: '调整搜索关键词后重试。',
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tableWidth = math.max(
                            constraints.maxWidth,
                            1900.0,
                          );
                          const flex = [
                            12,
                            6,
                            6,
                            6,
                            7,
                            7,
                            7,
                            6,
                            7,
                            7,
                            7,
                            7,
                            8,
                            7,
                          ];
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: tableWidth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const AccountTableHeader(
                                    flex: flex,
                                    labels: [
                                      '所属租户',
                                      '充值余额',
                                      '赠送余额',
                                      '保证金',
                                      '销售结算',
                                      '推广收益',
                                      '余额支付扣减',
                                      '已消耗',
                                      '开票占用',
                                      '退款冻结',
                                      '已退款',
                                      '余额调整',
                                      '当前余额',
                                      '可退款余额',
                                    ],
                                  ),
                                  for (
                                    var index = 0;
                                    index < tenants.length;
                                    index++
                                  )
                                    AccountTableRow(
                                      key: ValueKey(
                                        'balance-row-${tenants[index]}',
                                      ),
                                      flex: flex,
                                      showDivider: index != tenants.length - 1,
                                      cells: [
                                        Text(
                                          tenants[index],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '¥ ${billingStore.rechargeTotal(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.giftTotal(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.depositBalance(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.salesSettlementBalance(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.promotionIncomeBalance(tenants[index])}',
                                        ),
                                        _BalancePaymentDeductionCell(
                                          tenantName: tenants[index],
                                          total: billingStore.balanceDeduction(
                                            tenants[index],
                                          ),
                                          breakdown: billingStore
                                              .balancePaymentBreakdown(
                                                tenants[index],
                                              ),
                                        ),
                                        Text(
                                          '¥ ${billingStore.consumedTotal(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.invoicedTotal(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.reservedRefundAmount(tenants[index])}',
                                        ),
                                        Text(
                                          '¥ ${billingStore.completedRefundTotal(tenants[index])}',
                                        ),
                                        Text(
                                          _formatSignedAmount(
                                            billingStore.balanceAdjustmentTotal(
                                              tenants[index],
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '¥ ${billingStore.accountBalance(tenants[index])}',
                                          key: ValueKey(
                                            'balance-amount-${tenants[index]}',
                                          ),
                                          style: TextStyle(
                                            color: context.accountPrimary,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          '¥ ${billingStore.refundableAmount(tenants[index])}',
                                        ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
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

String _formatSignedAmount(int amount) {
  if (amount > 0) return '+ ¥ $amount';
  if (amount < 0) return '- ¥ ${amount.abs()}';
  return '¥ 0';
}

class _BalancePaymentDeductionCell extends StatelessWidget {
  const _BalancePaymentDeductionCell({
    required this.tenantName,
    required this.total,
    required this.breakdown,
  });

  final String tenantName;
  final int total;
  final Map<String, int> breakdown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      key: ValueKey('balance-payment-breakdown-$tenantName'),
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('¥ $total'),
        if (total > 0)
          for (final entry in breakdown.entries)
            Text(
              '${entry.key} ¥${entry.value}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
      ],
    );
  }
}
