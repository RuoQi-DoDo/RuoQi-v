import 'dart:math' as math;

import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

const _defaultPaymentMethodValue = '__default__';

/// 批量付款（运营后台）——对付款审核通过的结算记录批量发起付款。
class BatchPaymentPage extends StatelessWidget {
  const BatchPaymentPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('批量付款')),
      body: BatchPaymentBody(store: store),
    );
  }
}

class BatchPaymentBody extends StatefulWidget {
  const BatchPaymentBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<BatchPaymentBody> createState() => _BatchPaymentBodyState();
}

class _BatchPaymentBodyState extends State<BatchPaymentBody> {
  final _searchController = TextEditingController();
  final Set<String> _selectedIds = {};
  String _query = '';
  String _paymentMethod = _defaultPaymentMethodValue;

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
        final allPayable =
            billingStore.settlementBills
                .where((bill) => bill.isApproved)
                .toList()
              ..sort((a, b) {
                final byReviewedAt = b.reviewedAt.compareTo(a.reviewedAt);
                if (byReviewedAt != 0) return byReviewedAt;
                return b.createdAt.compareTo(a.createdAt);
              });
        final keyword = _query.trim().toLowerCase();
        final visible = allPayable
            .where((bill) {
              if (keyword.isEmpty) return true;
              return [
                bill.id,
                bill.tenantName,
                bill.applicationName,
                bill.method,
                bill.cycle,
                bill.amount.toString(),
                bill.remark,
                bill.reviewNote,
                bill.reviewedAt,
              ].any((value) => value.toLowerCase().contains(keyword));
            })
            .toList(growable: false);
        final selectedBills = allPayable
            .where((bill) => _selectedIds.contains(bill.id))
            .toList(growable: false);
        final visibleIds = visible.map((bill) => bill.id).toSet();
        final selectedVisible = visibleIds.where(_selectedIds.contains).length;
        final allSelected =
            visible.isNotEmpty && selectedVisible == visible.length;
        final someSelected = selectedVisible > 0 && !allSelected;
        final totalAmount = allPayable.fold(
          0,
          (total, bill) => total + bill.amount,
        );
        final selectedAmount = selectedBills.fold(
          0,
          (total, bill) => total + bill.amount,
        );
        final methods = [
          _defaultPaymentMethodValue,
          ...billingStore.paymentRules.payoutMethods,
        ];
        final methodValue = methods.contains(_paymentMethod)
            ? _paymentMethod
            : _defaultPaymentMethodValue;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '批量付款',
                description:
                    '对付款审核已通过的结算记录批量发起付款；可选择统一付款方式，付款成功后记录进入付款账单并同步到租户收款账单。',
                actions: [
                  AccountPrimaryButton(
                    key: const ValueKey('batch-payment-submit'),
                    label: '批量付款',
                    icon: Icons.payments_outlined,
                    onPressed: selectedBills.isEmpty ? null : _submit,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待付款笔数',
                    value: '${allPayable.length}',
                    note: '付款审核通过，等待批量付款',
                    highlight: allPayable.isNotEmpty,
                  ),
                  ReviewMetricCard(
                    label: '待付款总额',
                    value: '¥ $totalAmount',
                    note: '当前全部待付款结算金额',
                  ),
                  ReviewMetricCard(
                    label: '已选择',
                    value: '${selectedBills.length} 笔',
                    note: '合计 ¥ $selectedAmount',
                    highlight: selectedBills.isNotEmpty,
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
                            title: '待付款记录',
                            description:
                                '筛选结果 ${visible.length} 条 · 共 '
                                '${allPayable.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Wrap(
                            spacing: RuQiSpacing.md,
                            runSpacing: RuQiSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 360,
                                child: RuQiSearchField(
                                  key: const ValueKey('batch-payment-search'),
                                  hintText: '搜索付款编号、租户、应用或付款方式',
                                  controller: _searchController,
                                  onChanged: (value) =>
                                      setState(() => _query = value.trim()),
                                ),
                              ),
                              SizedBox(
                                width: 190,
                                child: RuQiFilterDropdown<String>(
                                  key: const ValueKey('batch-payment-method'),
                                  value: methodValue,
                                  items: [
                                    const DropdownMenuItem<String>(
                                      value: _defaultPaymentMethodValue,
                                      child: Text('默认付款方式'),
                                    ),
                                    for (final method
                                        in billingStore
                                            .paymentRules
                                            .payoutMethods)
                                      DropdownMenuItem<String>(
                                        value: method,
                                        child: Text(method),
                                      ),
                                  ],
                                  onChanged: (value) {
                                    if (value == null) return;
                                    setState(() => _paymentMethod = value);
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (visible.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.payments_outlined,
                        title: '暂无待付款记录',
                        description: '付款审核通过后的结算记录会进入这里，批量付款成功后移入付款账单。',
                      )
                    else
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final tableWidth = math.max(
                            constraints.maxWidth,
                            1500.0,
                          );
                          const flex = [5, 18, 17, 10, 10, 9, 10, 7, 14];
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: tableWidth,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AccountTableHeader(
                                    flex: flex,
                                    labels: [
                                      '',
                                      '付款编号',
                                      '所属租户',
                                      '类型',
                                      '应用',
                                      '金额',
                                      '默认付款方式',
                                      '结算周期',
                                      '审核时间',
                                    ],
                                  ),
                                  for (
                                    var index = 0;
                                    index < visible.length;
                                    index++
                                  )
                                    _BatchPaymentRow(
                                      key: ValueKey(
                                        'batch-payment-row-${visible[index].id}',
                                      ),
                                      bill: visible[index],
                                      flex: flex,
                                      selected: _selectedIds.contains(
                                        visible[index].id,
                                      ),
                                      showDivider: index != visible.length - 1,
                                      onSelected: (checked) => setState(() {
                                        if (checked) {
                                          _selectedIds.add(visible[index].id);
                                        } else {
                                          _selectedIds.remove(
                                            visible[index].id,
                                          );
                                        }
                                      }),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    if (visible.isNotEmpty) ...[
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: RuQiSpacing.lg,
                          vertical: RuQiSpacing.sm,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              key: const ValueKey('batch-payment-select-all'),
                              value: allSelected
                                  ? true
                                  : someSelected
                                  ? null
                                  : false,
                              tristate: true,
                              onChanged: visible.isEmpty
                                  ? null
                                  : (value) => setState(() {
                                      if (value == true) {
                                        _selectedIds.addAll(visibleIds);
                                      } else {
                                        _selectedIds.removeAll(visibleIds);
                                      }
                                    }),
                            ),
                            const SizedBox(width: RuQiSpacing.xs),
                            Expanded(
                              child: Text(
                                '全选当前结果 · 已选择 ${selectedBills.length} 笔，'
                                '合计 ¥ $selectedAmount',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ],
                        ),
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

  Future<void> _submit() async {
    final billingStore = widget.store.billingStore;
    final selectedBills = billingStore.settlementBills
        .where((bill) => bill.isApproved && _selectedIds.contains(bill.id))
        .toList(growable: false);
    if (selectedBills.isEmpty) {
      showAccountToast(context, '请选择需要付款的记录');
      return;
    }
    final totalAmount = selectedBills.fold(
      0,
      (total, bill) => total + bill.amount,
    );
    final method = _paymentMethod == _defaultPaymentMethodValue
        ? null
        : _paymentMethod;
    final methodLabel = method ?? '各记录默认付款方式';
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '确认批量付款',
      message:
          '确认对 ${selectedBills.length} 笔待付款记录发起付款，合计 ¥ $totalAmount，'
          '付款方式：$methodLabel。付款成功后将进入付款账单。',
      confirmLabel: '确认付款',
    );
    if (!confirmed || !mounted) return;
    try {
      final count = billingStore.batchPaySettlementBills(
        selectedBills.map((bill) => bill.id),
        paymentMethod: method,
      );
      if (!mounted) return;
      setState(() {
        _selectedIds.clear();
        _paymentMethod = _defaultPaymentMethodValue;
      });
      showAccountToast(context, '已批量付款 $count 笔，成功记录已进入付款账单');
    } on StateError catch (error) {
      showAccountToast(context, error.message);
    }
  }
}

class _BatchPaymentRow extends StatelessWidget {
  const _BatchPaymentRow({
    super.key,
    required this.bill,
    required this.flex,
    required this.selected,
    required this.showDivider,
    required this.onSelected,
  });

  final SettlementBill bill;
  final List<int> flex;
  final bool selected;
  final bool showDivider;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return AccountTableRow(
      flex: flex,
      showDivider: showDivider,
      cells: [
        Checkbox(
          key: ValueKey('batch-payment-select-${bill.id}'),
          value: selected,
          onChanged: (value) => onSelected(value == true),
        ),
        Text(bill.id, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(bill.tenantName, maxLines: 2, overflow: TextOverflow.ellipsis),
        const Text('结算付款'),
        Text(
          bill.applicationName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text('¥ ${bill.amount}'),
        Text(bill.method, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(bill.cycle),
        Text(
          bill.reviewedAt.isEmpty ? bill.createdAt : bill.reviewedAt,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
