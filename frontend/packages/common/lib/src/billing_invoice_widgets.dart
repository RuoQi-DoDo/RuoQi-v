import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'balance_ledger.dart';
import 'billing_invoices.dart';
import 'filter_dropdown.dart';
import 'form_fields.dart';
import 'search_field.dart';
import 'segmented_tabs.dart';
import 'theme/extension.dart';
import 'theme/tokens.dart';

const _allTenantsValue = '__all_tenants__';
const _allTenantsLabel = '全部租户';
const _allBalanceDirectionsValue = '__all_balance_directions__';
const _allBusinessTypesValue = '__all_business_types__';
const _invoiceFormMaxWidth = 760.0;
const _invoiceRemarkMaxLength = 200;
const _refundReasonMaxLength = 200;

/// 开票中心页签。
enum InvoiceCenterTab { apply, records }

enum RefundCenterTab { apply, history }

/// 账单列表面板：展示充值、赠送、订阅等账单类型与导出。
class BillingLedgerPanel extends StatefulWidget {
  const BillingLedgerPanel({
    super.key,
    required this.store,
    this.tenantName,
    this.tenantNames = const [],
    this.initialTenant,
    this.showTenantSelector = false,
    this.kinds,
    this.statuses,
    this.ledgerLabel = '账单',
    this.emptyTitle = '暂无账单',
    this.emptyDescription = '新的账单生成后会显示在这里。',
    this.idColumnLabel = '订单编号',
    this.shortTypeLabels = false,
    this.selectable = false,
    this.selectedIds = const {},
    this.canSelect,
    this.onSelectionChanged,
    this.keyPrefix = 'billing',
  });

  final BillingInvoiceStore store;

  /// 租户侧固定当前租户；平台侧留空并通过客户筛选查询。
  final String? tenantName;

  /// 平台侧可选客户。
  final List<String> tenantNames;

  final String? initialTenant;
  final bool showTenantSelector;
  final Set<RechargeBillKind>? kinds;
  final Set<String>? statuses;
  final String ledgerLabel;
  final String emptyTitle;
  final String emptyDescription;
  final String idColumnLabel;
  final bool shortTypeLabels;
  final bool selectable;
  final Set<String> selectedIds;
  final bool Function(RechargeBill bill)? canSelect;
  final ValueChanged<Set<String>>? onSelectionChanged;
  final String keyPrefix;

  @override
  State<BillingLedgerPanel> createState() => _BillingLedgerPanelState();
}

class _BillingLedgerPanelState extends State<BillingLedgerPanel> {
  String? _selectedTenant;

  @override
  void initState() {
    super.initState();
    _selectedTenant = widget.initialTenant;
  }

  String? get _scopeTenant {
    if (widget.tenantName != null) return widget.tenantName;
    return widget.showTenantSelector ? _selectedTenant : null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final allBills = widget.store.billsFor(tenantName: _scopeTenant);
        final bills = allBills
            .where((bill) {
              if (widget.kinds != null && !widget.kinds!.contains(bill.kind)) {
                return false;
              }
              if (widget.statuses != null &&
                  !widget.statuses!.contains(bill.status)) {
                return false;
              }
              return true;
            })
            .toList(growable: false);
        final theme = Theme.of(context);
        final selectableBills = widget.selectable
            ? bills
                  .where((bill) => widget.canSelect?.call(bill) ?? true)
                  .toList(growable: false)
            : const <RechargeBill>[];
        final selectedVisible = selectableBills
            .where((bill) => widget.selectedIds.contains(bill.id))
            .length;
        final allSelected =
            selectableBills.isNotEmpty &&
            selectedVisible == selectableBills.length;
        final someSelected = selectedVisible > 0 && !allSelected;
        final selectionHeader = widget.selectable
            ? Checkbox(
                key: ValueKey('${widget.keyPrefix}-select-all'),
                tristate: true,
                value: allSelected
                    ? true
                    : someSelected
                    ? null
                    : false,
                onChanged: selectableBills.isEmpty
                    ? null
                    : (value) {
                        final next = Set<String>.of(widget.selectedIds);
                        if (value == true) {
                          next.addAll(selectableBills.map((bill) => bill.id));
                        } else {
                          next.removeAll(
                            selectableBills.map((bill) => bill.id),
                          );
                        }
                        widget.onSelectionChanged?.call(next);
                      },
              )
            : null;
        final flex = widget.selectable
            ? widget.showTenantSelector
                  ? const [6, 16, 12, 7, 11, 8, 9, 10, 21]
                  : const [6, 20, 8, 11, 10, 10, 12, 23]
            : widget.showTenantSelector
            ? const [17, 13, 8, 12, 8, 9, 11, 22]
            : const [22, 9, 12, 10, 10, 12, 25];
        final selector = widget.showTenantSelector
            ? _TenantDropdown(
                key: ValueKey('${widget.keyPrefix}-tenant'),
                keyPrefix: '${widget.keyPrefix}-tenant',
                value: _selectedTenant ?? _allTenantsValue,
                tenantNames: widget.tenantNames,
                allowAll: true,
                onChanged: (value) {
                  setState(() {
                    _selectedTenant = value == _allTenantsValue ? null : value;
                  });
                },
              )
            : null;
        final export = FilledButton(
          key: ValueKey('${widget.keyPrefix}-export'),
          onPressed: bills.isEmpty ? null : () => _export(bills),
          child: const Text('导出'),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (selector != null) ...[
              Row(children: [selector, const Spacer(), export]),
              const SizedBox(height: RuQiSpacing.md),
            ] else ...[
              Align(alignment: Alignment.centerRight, child: export),
              const SizedBox(height: RuQiSpacing.md),
            ],
            _FinancePanel(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (bills.isEmpty)
                    _FinanceEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: widget.emptyTitle,
                      description: widget.emptyDescription,
                    )
                  else ...[
                    _FinanceTableHeader(
                      flex: flex,
                      leading: selectionHeader,
                      labels: widget.showTenantSelector
                          ? [
                              widget.idColumnLabel,
                              '所属租户',
                              '类型',
                              '应用',
                              '状态',
                              '金额',
                              '支付方式',
                              '创建时间',
                            ]
                          : [
                              widget.idColumnLabel,
                              '类型',
                              '应用',
                              '状态',
                              '金额',
                              '支付方式',
                              '创建时间',
                            ],
                    ),
                    for (final (index, bill) in bills.indexed)
                      _FinanceTableRow(
                        key: ValueKey('${widget.keyPrefix}-bill-${bill.id}'),
                        flex: flex,
                        showDivider: index != bills.length - 1,
                        cells: [
                          if (widget.selectable)
                            Checkbox(
                              key: ValueKey(
                                '${widget.keyPrefix}-select-${bill.id}',
                              ),
                              value: widget.selectedIds.contains(bill.id),
                              onChanged: (widget.canSelect?.call(bill) ?? true)
                                  ? (checked) {
                                      final next = Set<String>.of(
                                        widget.selectedIds,
                                      );
                                      if (checked == true) {
                                        next.add(bill.id);
                                      } else {
                                        next.remove(bill.id);
                                      }
                                      widget.onSelectionChanged?.call(next);
                                    }
                                  : null,
                            ),
                          _EllipsisText(bill.id, maxLines: 2),
                          if (widget.showTenantSelector)
                            _EllipsisText(bill.tenantName),
                          _EllipsisText(
                            widget.shortTypeLabels
                                ? bill.kind.shortLabel
                                : bill.kind.label,
                          ),
                          _EllipsisText(bill.applicationName),
                          _FinanceStatus(
                            label: bill.status,
                            color: bill.isSuccess
                                ? _successColor(theme)
                                : bill.status == RechargeBillStatus.refunded ||
                                      bill.status ==
                                          RechargeBillStatus.payable ||
                                      bill.status == RechargeBillStatus.pending
                                ? _warningColor(theme)
                                : _mutedColor(theme),
                          ),
                          Text('¥ ${bill.amount}'),
                          _EllipsisText(bill.method),
                          _EllipsisText(bill.createdAt, maxLines: 2),
                        ],
                      ),
                  ],
                  if (bills.isNotEmpty) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: RuQiSpacing.lg,
                        vertical: RuQiSpacing.sm,
                      ),
                      child: Text(
                        '共 ${bills.length} 条${widget.ledgerLabel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _mutedColor(theme),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _export(List<RechargeBill> bills) {
    _showMessage('已导出 ${bills.length} 条${widget.ledgerLabel}（演示）');
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 余额流水面板：展示账户余额的充值、赠送、消费、开票占用、支付及退款变动。
class BalanceLedgerPanel extends StatefulWidget {
  const BalanceLedgerPanel({
    super.key,
    required this.store,
    this.tenantName,
    this.tenantNames = const [],
    this.showTenantSelector = false,
    this.keyPrefix = 'balance-ledger',
  });

  final BillingInvoiceStore store;

  /// 租户侧固定当前租户；平台侧留空并通过客户筛选查询。
  final String? tenantName;

  /// 平台侧可选客户。
  final List<String> tenantNames;
  final bool showTenantSelector;
  final String keyPrefix;

  @override
  State<BalanceLedgerPanel> createState() => _BalanceLedgerPanelState();
}

class _BalanceLedgerPanelState extends State<BalanceLedgerPanel> {
  final _searchController = TextEditingController();
  String? _selectedTenant;
  String _query = '';
  String _directionValue = _allBalanceDirectionsValue;
  String _businessTypeValue = _allBusinessTypesValue;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String? get _scopeTenant {
    if (widget.tenantName != null) return widget.tenantName;
    return widget.showTenantSelector ? _selectedTenant : null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final direction = BalanceLedgerDirection.values
            .where((item) => item.label == _directionValue)
            .firstOrNull;
        final businessType = BalanceLedgerBusinessType.values
            .where((item) => item.label == _businessTypeValue)
            .firstOrNull;
        final entries = widget.store.balanceLedgerFor(
          tenantName: _scopeTenant,
          direction: direction,
          businessType: businessType,
          query: _query,
        );
        final increased = entries
            .where((entry) => entry.increasesBalance)
            .fold(0, (total, entry) => total + entry.amount);
        final decreased = entries
            .where((entry) => !entry.increasesBalance)
            .fold(0, (total, entry) => total + entry.amount);
        final hasFilters =
            direction != null ||
            businessType != null ||
            _query.isNotEmpty ||
            _selectedTenant != null;
        final selector = widget.showTenantSelector
            ? _TenantDropdown(
                key: ValueKey('${widget.keyPrefix}-tenant'),
                keyPrefix: '${widget.keyPrefix}-tenant',
                value: _selectedTenant ?? _allTenantsValue,
                tenantNames: widget.tenantNames,
                allowAll: true,
                onChanged: (value) {
                  setState(() {
                    _selectedTenant = value == _allTenantsValue ? null : value;
                  });
                },
              )
            : null;
        final flex = widget.showTenantSelector
            ? const [13, 13, 7, 10, 9, 15, 11, 10, 10, 10, 14]
            : const [14, 8, 11, 10, 17, 12, 11, 11, 11, 16];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: RuQiSpacing.md,
              runSpacing: RuQiSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ?selector,
                SizedBox(
                  width: 132,
                  child: RuQiFilterDropdown<String>(
                    key: ValueKey('${widget.keyPrefix}-direction'),
                    value: _directionValue,
                    items: [
                      const DropdownMenuItem<String>(
                        value: _allBalanceDirectionsValue,
                        child: Text('全部方向'),
                      ),
                      for (final item in BalanceLedgerDirection.values)
                        DropdownMenuItem<String>(
                          value: item.label,
                          child: Text(item.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _directionValue = value);
                    },
                  ),
                ),
                SizedBox(
                  width: 148,
                  child: RuQiFilterDropdown<String>(
                    key: ValueKey('${widget.keyPrefix}-type'),
                    value: _businessTypeValue,
                    items: [
                      const DropdownMenuItem<String>(
                        value: _allBusinessTypesValue,
                        child: Text('全部业务类型'),
                      ),
                      for (final item in BalanceLedgerBusinessType.values)
                        DropdownMenuItem<String>(
                          value: item.label,
                          child: Text(item.label),
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() => _businessTypeValue = value);
                    },
                  ),
                ),
                SizedBox(
                  width: 280,
                  child: RuQiSearchField(
                    key: ValueKey('${widget.keyPrefix}-search'),
                    hintText: '搜索关联单号、渠道或备注',
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value.trim()),
                  ),
                ),
                if (hasFilters)
                  TextButton(
                    key: ValueKey('${widget.keyPrefix}-reset'),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _selectedTenant = null;
                        _query = '';
                        _directionValue = _allBalanceDirectionsValue;
                        _businessTypeValue = _allBusinessTypesValue;
                      });
                    },
                    child: const Text('重置'),
                  ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.md),
            _FinancePanel(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: RuQiSpacing.lg,
                      vertical: RuQiSpacing.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '共 ${entries.length} 条 · '
                            '余额增加 ¥ $increased · 余额减少 ¥ $decreased',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _mutedColor(theme),
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                        TextButton(
                          key: ValueKey('${widget.keyPrefix}-export'),
                          onPressed: entries.isEmpty
                              ? null
                              : () => _showMessage(
                                  '已导出 ${entries.length} 条余额流水（演示）',
                                ),
                          child: const Text('导出'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  if (entries.isEmpty)
                    const _FinanceEmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: '暂无符合条件的余额流水',
                      description: '调整客户、方向、业务类型或搜索关键词后重试。',
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final tableWidth = constraints.maxWidth < 1640
                            ? 1640.0
                            : constraints.maxWidth;
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: tableWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _FinanceTableHeader(
                                  flex: flex,
                                  labels: widget.showTenantSelector
                                      ? const [
                                          '交易时间',
                                          '所属租户',
                                          '方向',
                                          '业务类型',
                                          '应用',
                                          '关联单号',
                                          '渠道 / 卡包',
                                          '变动金额',
                                          '变动前余额',
                                          '变动后余额',
                                          '备注',
                                        ]
                                      : const [
                                          '交易时间',
                                          '方向',
                                          '业务类型',
                                          '应用',
                                          '关联单号',
                                          '渠道 / 卡包',
                                          '变动金额',
                                          '变动前余额',
                                          '变动后余额',
                                          '备注',
                                        ],
                                ),
                                for (
                                  var index = 0;
                                  index < entries.length;
                                  index++
                                )
                                  _FinanceTableRow(
                                    key: ValueKey(
                                      '${widget.keyPrefix}-entry-${entries[index].id}',
                                    ),
                                    flex: flex,
                                    showDivider: index != entries.length - 1,
                                    cells: [
                                      _EllipsisText(
                                        entries[index].occurredAt,
                                        maxLines: 2,
                                      ),
                                      if (widget.showTenantSelector)
                                        _EllipsisText(
                                          entries[index].tenantName,
                                        ),
                                      _FinanceStatus(
                                        label: entries[index].direction.label,
                                        color:
                                            switch (entries[index].direction) {
                                              BalanceLedgerDirection.income =>
                                                _successColor(theme),
                                              BalanceLedgerDirection.expense =>
                                                theme.colorScheme.error,
                                              BalanceLedgerDirection.freeze =>
                                                _warningColor(theme),
                                              BalanceLedgerDirection.unfreeze =>
                                                theme.colorScheme.primary,
                                            },
                                      ),
                                      _EllipsisText(
                                        entries[index].businessType.label,
                                      ),
                                      _EllipsisText(
                                        entries[index].applicationName,
                                      ),
                                      _EllipsisText(
                                        entries[index].relatedOrderId.isEmpty
                                            ? '—'
                                            : entries[index].relatedOrderId,
                                        maxLines: 2,
                                      ),
                                      _EllipsisText(
                                        entries[index].channel.isEmpty
                                            ? '—'
                                            : entries[index].channel,
                                      ),
                                      Text(
                                        '${entries[index].increasesBalance ? '+' : '-'} ¥ ${entries[index].amount}',
                                        key: ValueKey(
                                          '${widget.keyPrefix}-amount-${entries[index].id}',
                                        ),
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color:
                                                  entries[index]
                                                      .increasesBalance
                                                  ? _successColor(theme)
                                                  : entries[index].direction ==
                                                        BalanceLedgerDirection
                                                            .freeze
                                                  ? _warningColor(theme)
                                                  : theme.colorScheme.error,
                                              fontWeight: FontWeight.w600,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                      Text(
                                        '¥ ${entries[index].balanceBefore}',
                                        style: const TextStyle(
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      Text(
                                        '¥ ${entries[index].balanceAfter}',
                                        style: const TextStyle(
                                          fontFeatures: [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                      _EllipsisText(
                                        entries[index].remark.isEmpty
                                            ? '—'
                                            : entries[index].remark,
                                        maxLines: 2,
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
        );
      },
    );
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 平台付款 / 租户收款账单列表，退款作为其中一个业务类型。
class SettlementBillsPanel extends StatefulWidget {
  const SettlementBillsPanel({
    super.key,
    required this.store,
    required this.ledgerLabel,
    this.idColumnLabel = '单号',
    this.settlementTypeLabel = '结算付款',
    this.includeRefunds = true,
    this.successfulOnly = false,
    this.statuses,
    this.tenantName,
    this.tenantNames = const [],
    this.initialTenant,
    this.showTenantSelector = false,
    this.emptyDescription = '新的结算或退款账单生成后会显示在这里。',
    this.selectable = false,
    this.selectedIds = const {},
    this.canSelect,
    this.onSelectionChanged,
    this.onViewSettlement,
    this.keyPrefix = 'settlement-billing',
  });

  final BillingInvoiceStore store;
  final String ledgerLabel;
  final String idColumnLabel;
  final String settlementTypeLabel;
  final bool includeRefunds;
  final bool successfulOnly;
  final Set<String>? statuses;
  final String? tenantName;
  final List<String> tenantNames;
  final String? initialTenant;
  final bool showTenantSelector;
  final String emptyDescription;
  final bool selectable;
  final Set<String> selectedIds;
  final bool Function(String id, String status)? canSelect;
  final ValueChanged<Set<String>>? onSelectionChanged;
  final ValueChanged<SettlementBill>? onViewSettlement;
  final String keyPrefix;

  @override
  State<SettlementBillsPanel> createState() => _SettlementBillsPanelState();
}

class _SettlementBillsPanelState extends State<SettlementBillsPanel> {
  String? _selectedTenant;

  @override
  void initState() {
    super.initState();
    _selectedTenant = widget.initialTenant;
  }

  String? get _scopeTenant {
    if (widget.tenantName != null) return widget.tenantName;
    return widget.showTenantSelector ? _selectedTenant : null;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final theme = Theme.of(context);
        final showActions = widget.onViewSettlement != null;
        final settlementBills = widget.store
            .settlementBillsFor(tenantName: _scopeTenant)
            .where(
              (bill) =>
                  !widget.successfulOnly ||
                  bill.status == SettlementBillStatus.success,
            )
            .where(
              (bill) =>
                  widget.statuses == null ||
                  widget.statuses!.contains(bill.status),
            );
        final refundRequests = widget.includeRefunds
            ? widget.store
                  .refundRequestsFor(tenantName: _scopeTenant)
                  .where(
                    (request) =>
                        !widget.successfulOnly ||
                        request.status == RefundRequestStatus.completed,
                  )
                  .where(
                    (request) =>
                        widget.statuses == null ||
                        widget.statuses!.contains(request.status),
                  )
            : const <RefundRequest>[];
        final bills = <_SettlementLedgerEntry>[
          for (final bill in settlementBills)
            _SettlementLedgerEntry.fromSettlement(bill),
          for (final request in refundRequests)
            _SettlementLedgerEntry.fromRefund(request),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        final selectableBills = widget.selectable
            ? bills
                  .where(
                    (bill) =>
                        widget.canSelect?.call(bill.id, bill.status) ?? true,
                  )
                  .toList(growable: false)
            : const <_SettlementLedgerEntry>[];
        final selectedVisible = selectableBills
            .where((bill) => widget.selectedIds.contains(bill.id))
            .length;
        final allSelected =
            selectableBills.isNotEmpty &&
            selectedVisible == selectableBills.length;
        final someSelected = selectedVisible > 0 && !allSelected;
        final selectionHeader = widget.selectable
            ? Checkbox(
                key: ValueKey('${widget.keyPrefix}-select-all'),
                tristate: true,
                value: allSelected
                    ? true
                    : someSelected
                    ? null
                    : false,
                onChanged: selectableBills.isEmpty
                    ? null
                    : (value) {
                        final next = Set<String>.of(widget.selectedIds);
                        if (value == true) {
                          next.addAll(selectableBills.map((bill) => bill.id));
                        } else {
                          next.removeAll(
                            selectableBills.map((bill) => bill.id),
                          );
                        }
                        widget.onSelectionChanged?.call(next);
                      },
              )
            : null;
        final flex = widget.selectable
            ? widget.showTenantSelector
                  ? showActions
                        ? const [6, 14, 10, 6, 9, 8, 8, 7, 6, 18, 8]
                        : const [6, 15, 11, 7, 10, 8, 9, 7, 7, 20]
                  : showActions
                  ? const [6, 17, 7, 10, 8, 10, 7, 7, 18, 10]
                  : const [6, 19, 7, 11, 8, 11, 8, 8, 22]
            : widget.showTenantSelector
            ? showActions
                  ? const [15, 10, 6, 10, 8, 9, 6, 6, 20, 10]
                  : const [16, 12, 7, 11, 8, 10, 7, 7, 22]
            : showActions
            ? const [18, 7, 10, 8, 11, 7, 8, 21, 10]
            : const [20, 8, 12, 9, 12, 8, 9, 22];
        final selector = widget.showTenantSelector
            ? _TenantDropdown(
                key: ValueKey('${widget.keyPrefix}-tenant'),
                keyPrefix: '${widget.keyPrefix}-tenant',
                value: _selectedTenant ?? _allTenantsValue,
                tenantNames: widget.tenantNames,
                allowAll: true,
                onChanged: (value) {
                  setState(() {
                    _selectedTenant = value == _allTenantsValue ? null : value;
                  });
                },
              )
            : null;
        final export = FilledButton(
          key: ValueKey('${widget.keyPrefix}-export'),
          onPressed: bills.isEmpty ? null : () => _export(bills),
          child: const Text('导出'),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (selector != null) ...[
              Row(children: [selector, const Spacer(), export]),
              const SizedBox(height: RuQiSpacing.md),
            ] else
              Align(alignment: Alignment.centerRight, child: export),
            if (!widget.showTenantSelector)
              const SizedBox(height: RuQiSpacing.md),
            _FinancePanel(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (bills.isEmpty)
                    _FinanceEmptyState(
                      key: ValueKey('${widget.keyPrefix}-empty'),
                      icon: Icons.account_balance_wallet_outlined,
                      title: '暂无${widget.ledgerLabel}',
                      description: widget.emptyDescription,
                    )
                  else ...[
                    _FinanceTableHeader(
                      flex: flex,
                      leading: selectionHeader,
                      labels: widget.showTenantSelector
                          ? [
                              widget.idColumnLabel,
                              '所属租户',
                              '类型',
                              '应用',
                              '金额',
                              '付款方式',
                              '结算周期',
                              '状态',
                              '创建时间',
                              if (showActions) '操作',
                            ]
                          : [
                              widget.idColumnLabel,
                              '类型',
                              '应用',
                              '金额',
                              '付款方式',
                              '结算周期',
                              '状态',
                              '创建时间',
                              if (showActions) '操作',
                            ],
                    ),
                    for (final (index, bill) in bills.indexed)
                      _FinanceTableRow(
                        key: ValueKey('${widget.keyPrefix}-bill-${bill.id}'),
                        flex: flex,
                        showDivider: index != bills.length - 1,
                        cells: [
                          if (widget.selectable)
                            Checkbox(
                              key: ValueKey(
                                '${widget.keyPrefix}-select-${bill.id}',
                              ),
                              value: widget.selectedIds.contains(bill.id),
                              onChanged:
                                  (widget.canSelect?.call(
                                        bill.id,
                                        bill.status,
                                      ) ??
                                      true)
                                  ? (checked) {
                                      final next = Set<String>.of(
                                        widget.selectedIds,
                                      );
                                      if (checked == true) {
                                        next.add(bill.id);
                                      } else {
                                        next.remove(bill.id);
                                      }
                                      widget.onSelectionChanged?.call(next);
                                    }
                                  : null,
                            ),
                          _EllipsisText(bill.id, maxLines: 2),
                          if (widget.showTenantSelector)
                            _EllipsisText(bill.tenantName),
                          _EllipsisText(
                            bill.isRefund ? '退款' : widget.settlementTypeLabel,
                          ),
                          _EllipsisText(bill.applicationName),
                          _EllipsisText(bill.amountLabel, maxLines: 2),
                          _EllipsisText(bill.method),
                          _EllipsisText(bill.cycleLabel),
                          _FinanceStatus(
                            label: bill.status,
                            color: bill.statusColor(theme),
                          ),
                          _EllipsisText(bill.createdAt, maxLines: 2),
                          if (showActions)
                            bill.sourceBill == null
                                ? const Text('—')
                                : TextButton(
                                    key: ValueKey(
                                      '${widget.keyPrefix}-detail-${bill.id}',
                                    ),
                                    onPressed: () =>
                                        widget.onViewSettlement!(
                                          bill.sourceBill!,
                                        ),
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(0, 32),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      alignment: Alignment.centerLeft,
                                    ),
                                    child: const Text('详情'),
                                  ),
                        ],
                      ),
                  ],
                  if (bills.isNotEmpty) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: RuQiSpacing.lg,
                        vertical: RuQiSpacing.sm,
                      ),
                      child: Text(
                        '共 ${bills.length} 条${widget.ledgerLabel}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _mutedColor(theme),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _export(List<_SettlementLedgerEntry> bills) {
    _showMessage('已导出 ${bills.length} 条${widget.ledgerLabel}（演示）');
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SettlementLedgerEntry {
  const _SettlementLedgerEntry({
    required this.id,
    required this.tenantName,
    required this.amount,
    required this.actualAmount,
    required this.status,
    required this.method,
    required this.cycle,
    required this.createdAt,
    required this.isRefund,
    required this.applicationName,
    this.sourceBill,
  });

  factory _SettlementLedgerEntry.fromSettlement(SettlementBill bill) {
    return _SettlementLedgerEntry(
      id: bill.id,
      tenantName: bill.tenantName,
      amount: bill.amount,
      actualAmount: 0,
      status: bill.status,
      method: bill.method,
      cycle: bill.cycle,
      createdAt: bill.createdAt,
      isRefund: false,
      applicationName: bill.applicationName,
      sourceBill: bill,
    );
  }

  factory _SettlementLedgerEntry.fromRefund(RefundRequest request) {
    return _SettlementLedgerEntry(
      id: request.id,
      tenantName: request.tenantName,
      amount: request.amount,
      actualAmount: request.actualAmount,
      status: request.status,
      method: '原路退回',
      cycle: '',
      createdAt: request.appliedAt,
      isRefund: true,
      applicationName: request.applicationName,
    );
  }

  final String id;
  final String tenantName;
  final int amount;
  final int actualAmount;
  final String status;
  final String method;
  final String cycle;
  final String createdAt;
  final bool isRefund;
  final String applicationName;
  final SettlementBill? sourceBill;

  String get amountLabel {
    if (isRefund && actualAmount > 0 && actualAmount != amount) {
      return '实退 ¥ $actualAmount（应退 ¥ $amount）';
    }
    final resolved = isRefund && actualAmount > 0 ? actualAmount : amount;
    return '¥ $resolved';
  }

  String get cycleLabel => isRefund || cycle.isEmpty ? '—' : cycle;

  Color statusColor(ThemeData theme) {
    if (isRefund) {
      final infoColor =
          theme.extension<RuQiThemeExtension>()?.info ??
          theme.colorScheme.primary;
      return switch (status) {
        RefundRequestStatus.completed => _successColor(theme),
        RefundRequestStatus.rejected => theme.colorScheme.error,
        RefundRequestStatus.processing => infoColor,
        _ => _warningColor(theme),
      };
    }
    return switch (status) {
      SettlementBillStatus.success => _successColor(theme),
      SettlementBillStatus.processing => _warningColor(theme),
      SettlementBillStatus.approved => theme.colorScheme.primary,
      _ => _mutedColor(theme),
    };
  }
}

/// 申请开票 / 开票记录共用面板。
///
/// [showTabs] 控制是否显示页签；开票记录页通过“申请开票”按钮进入独立内容视图，
/// 因此不显示页签，并在提交成功后通过 [onSubmitted] 返回记录列表。
class InvoiceCenterPanel extends StatefulWidget {
  const InvoiceCenterPanel({
    super.key,
    required this.store,
    this.tenantName,
    this.tenantNames = const [],
    this.initialTenant,
    this.showTenantSelector = false,
    this.initialTab = InvoiceCenterTab.apply,
    this.showTabs = true,
    this.onSubmitted,
    this.keyPrefix = 'invoice',
  });

  final BillingInvoiceStore store;
  final String? tenantName;
  final List<String> tenantNames;
  final String? initialTenant;
  final bool showTenantSelector;
  final InvoiceCenterTab initialTab;
  final bool showTabs;
  final VoidCallback? onSubmitted;

  final String keyPrefix;

  @override
  State<InvoiceCenterPanel> createState() => _InvoiceCenterPanelState();
}

class _InvoiceCenterPanelState extends State<InvoiceCenterPanel> {
  final _amountController = TextEditingController();
  final _emailController = TextEditingController();
  final _titleController = TextEditingController();
  final _taxpayerController = TextEditingController();
  final _remarkController = TextEditingController();

  InvoiceCenterTab _tab = InvoiceCenterTab.apply;
  InvoiceApplicationMode _mode = InvoiceApplicationMode.recharge;
  InvoiceTitleType _titleType = InvoiceTitleType.company;
  InvoiceType _invoiceType = InvoiceType.general;
  String? _selectedTenant;
  String _companyTitleDraft = '';
  String _companyTaxpayerDraft = '';

  String? _amountError;
  String? _emailError;
  String? _titleError;
  String? _taxpayerError;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _selectedTenant = _initialTenant();
  }

  @override
  void didUpdateWidget(covariant InvoiceCenterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = widget.initialTab;
      _selectedTenant = _initialTenant();
    }
    if (oldWidget.tenantName != widget.tenantName) {
      _selectedTenant = _initialTenant();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _emailController.dispose();
    _titleController.dispose();
    _taxpayerController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  String? _firstTenant() {
    if (widget.tenantNames.isNotEmpty) return widget.tenantNames.first;
    return widget.tenantName;
  }

  String? _initialTenant() {
    if (widget.tenantName != null) return widget.tenantName;
    if (widget.initialTenant != null) return widget.initialTenant;
    if (widget.initialTab == InvoiceCenterTab.apply) return _firstTenant();
    return null;
  }

  String? get _applyTenant {
    if (widget.tenantName != null) return widget.tenantName;
    return _selectedTenant ?? _firstTenant();
  }

  String? get _recordTenant {
    if (widget.tenantName != null) return widget.tenantName;
    return widget.showTenantSelector ? _selectedTenant : widget.tenantName;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final header = _buildHeader(context);
        final content = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) ...[
              header,
              const SizedBox(height: RuQiSpacing.lg),
            ],
            if (_tab == InvoiceCenterTab.apply)
              _buildApplyForm(context)
            else
              _buildRecords(context),
          ],
        );
        return _FinancePanel(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          child: content,
        );
      },
    );
  }

  Widget? _buildHeader(BuildContext context) {
    final Widget? tabs = widget.showTabs
        ? RuQiSegmentedTabs<InvoiceCenterTab>(
            items: const [
              (InvoiceCenterTab.apply, '申请发票'),
              (InvoiceCenterTab.records, '开票记录'),
            ],
            selected: _tab,
            onChanged: _switchTab,
            itemKey: (value) =>
                ValueKey('${widget.keyPrefix}-tab-${value.name}'),
          )
        : null;
    if (!widget.showTenantSelector) return tabs;
    return LayoutBuilder(
      builder: (context, constraints) {
        final selector = _TenantDropdown(
          key: ValueKey('${widget.keyPrefix}-tenant'),
          keyPrefix: '${widget.keyPrefix}-tenant',
          value: _tab == InvoiceCenterTab.apply
              ? (_applyTenant ?? _allTenantsValue)
              : (_selectedTenant ?? _allTenantsValue),
          tenantNames: widget.tenantNames,
          allowAll: _tab == InvoiceCenterTab.records,
          onChanged: (value) {
            setState(() {
              _selectedTenant = value == _allTenantsValue ? null : value;
            });
          },
        );
        if (tabs == null) {
          return Align(alignment: Alignment.centerLeft, child: selector);
        }
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tabs,
              const SizedBox(height: RuQiSpacing.sm),
              selector,
            ],
          );
        }
        return Row(children: [tabs, const Spacer(), selector]);
      },
    );
  }

  void _switchTab(InvoiceCenterTab next) {
    setState(() {
      _tab = next;
      if (next == InvoiceCenterTab.apply && _selectedTenant == null) {
        _selectedTenant = _firstTenant();
      }
    });
  }

  List<String> _invoiceRuleLines(InvoiceRuleConfig rules) {
    return [
      if (rules.requireCompanyTitleVerified)
        '企业用户开具发票时，发票抬头需要与实名认证信息一致'
      else
        '企业用户开具发票时，请确保发票抬头信息准确有效',
      if (rules.requireReview) '开票申请提交后需经商业运营审核，审核通过后进入开票流程',
      '目前开票周期为 ${rules.processingDays} 个工作日左右，将以邮件形式发送到邮箱',
      '已开具发票的金额不予退款',
      if (rules.lockAfterSubmit)
        '开票信息一经提交，无法修改，如有问题，请联系我们'
      else
        '开票信息提交后如需修改，请联系平台运营处理',
    ];
  }

  Widget _buildApplyForm(BuildContext context) {
    final theme = Theme.of(context);
    final rules = widget.store.invoiceRules;
    final mode =
        _mode == InvoiceApplicationMode.consumption &&
            !rules.allowConsumptionMode
        ? InvoiceApplicationMode.recharge
        : _mode;
    final titleType =
        _titleType == InvoiceTitleType.individual && !rules.allowPersonalTitle
        ? InvoiceTitleType.company
        : _titleType;
    final invoiceType =
        _invoiceType == InvoiceType.special &&
            (!rules.allowSpecialInvoice ||
                titleType == InvoiceTitleType.individual)
        ? InvoiceType.general
        : _invoiceType;
    final tenant = _applyTenant;
    final available = tenant == null
        ? 0
        : widget.store.availableInvoiceAmount(tenant, mode);
    final savedTitleRecords = tenant == null
        ? const <InvoiceRecord>[]
        : widget.store.savedCompanyTitleRecords(tenant);
    final integerFormatter = FilteringTextInputFormatter.digitsOnly;
    final labelStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final infoColor =
        theme.extension<RuQiThemeExtension>()?.info ??
        theme.colorScheme.primary;
    final helperStyle = theme.textTheme.bodySmall?.copyWith(
      color: _mutedColor(theme),
      height: 1.45,
    );
    final linkStyle = theme.textTheme.bodySmall?.copyWith(
      color: infoColor,
      fontWeight: FontWeight.w600,
    );
    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _FieldLabel('开票策略', style: labelStyle),
        const SizedBox(height: RuQiSpacing.xs),
        for (final (index, rule) in _invoiceRuleLines(rules).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('${index + 1}. $rule', style: helperStyle),
          ),
        const SizedBox(height: RuQiSpacing.lg),
        _FieldLabel('开票方式', style: labelStyle),
        const SizedBox(height: RuQiSpacing.xs),
        RuQiSegmentedTabs<InvoiceApplicationMode>(
          items: [
            (
              InvoiceApplicationMode.recharge,
              InvoiceApplicationMode.recharge.label,
            ),
            if (rules.allowConsumptionMode)
              (
                InvoiceApplicationMode.consumption,
                InvoiceApplicationMode.consumption.label,
              ),
          ],
          selected: mode,
          onChanged: (value) {
            setState(() {
              _mode = value;
              _amountError = null;
            });
          },
          itemKey: (value) =>
              ValueKey('${widget.keyPrefix}-mode-${value.name}'),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _FieldLabel(
          '可开票金额（${mode == InvoiceApplicationMode.recharge ? '充值金额' : '消耗金额'} - 已申请/已开票/开票中金额）',
          style: labelStyle,
        ),
        const SizedBox(height: 6),
        Text(
          '¥ $available',
          key: ValueKey('${widget.keyPrefix}-available-amount'),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _FieldLabel('开票金额', style: labelStyle, isRequired: true),
        const SizedBox(height: RuQiSpacing.xs),
        TextField(
          key: ValueKey('${widget.keyPrefix}-amount'),
          controller: _amountController,
          keyboardType: TextInputType.number,
          inputFormatters: [integerFormatter],
          onChanged: (_) {
            if (_amountError != null) {
              setState(() => _amountError = null);
            }
          },
          decoration: InputDecoration(
            hintText: '请输入开票金额',
            prefixText: '¥ ',
            errorText: _amountError,
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _FieldLabel('邮箱（用于接收电子发票）', style: labelStyle, isRequired: true),
        const SizedBox(height: RuQiSpacing.xs),
        TextField(
          key: ValueKey('${widget.keyPrefix}-email'),
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) {
            if (_emailError != null) {
              setState(() => _emailError = null);
            }
          },
          decoration: InputDecoration(
            hintText: '请输入邮箱',
            errorText: _emailError,
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _FieldLabel('抬头类型', style: labelStyle),
        const SizedBox(height: RuQiSpacing.xs),
        RuQiSegmentedTabs<InvoiceTitleType>(
          items: [
            (InvoiceTitleType.company, InvoiceTitleType.company.label),
            if (rules.allowPersonalTitle)
              (InvoiceTitleType.individual, InvoiceTitleType.individual.label),
          ],
          selected: titleType,
          onChanged: _selectTitleType,
          itemKey: (value) =>
              ValueKey('${widget.keyPrefix}-title-${value.name}'),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _FieldLabel('开票类型', style: labelStyle),
        const SizedBox(height: RuQiSpacing.xs),
        RuQiSegmentedTabs<InvoiceType>(
          items: [
            (InvoiceType.general, InvoiceType.general.label),
            if (titleType == InvoiceTitleType.company &&
                rules.allowSpecialInvoice)
              (InvoiceType.special, InvoiceType.special.label),
          ],
          selected: invoiceType,
          onChanged: (value) => setState(() => _invoiceType = value),
          itemKey: (value) =>
              ValueKey('${widget.keyPrefix}-type-${value.name}'),
        ),
        const SizedBox(height: RuQiSpacing.md),
        if (titleType == InvoiceTitleType.company)
          Row(
            children: [
              Expanded(
                child: _FieldLabel('发票抬头', style: labelStyle, isRequired: true),
              ),
              TextButton(
                key: ValueKey('${widget.keyPrefix}-title-help'),
                onPressed: _showTitleHelp,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('没有查询到抬头？'),
              ),
            ],
          )
        else
          _FieldLabel('发票抬头', style: labelStyle, isRequired: true),
        const SizedBox(height: RuQiSpacing.xs),
        TextField(
          key: ValueKey('${widget.keyPrefix}-title'),
          controller: _titleController,
          readOnly: titleType == InvoiceTitleType.individual,
          onChanged: (_) {
            if (_titleError != null) {
              setState(() => _titleError = null);
            }
          },
          decoration: InputDecoration(
            hintText: titleType == InvoiceTitleType.company ? '请输入发票抬头' : null,
            errorText: _titleError,
            suffixIcon: titleType == InvoiceTitleType.company
                ? _InvoiceTitlePicker(
                    key: ValueKey('${widget.keyPrefix}-title-options'),
                    keyPrefix: widget.keyPrefix,
                    records: savedTitleRecords,
                    onSelected: _applySavedTitle,
                  )
                : null,
            suffixIconConstraints: const BoxConstraints(
              minWidth: 42,
              minHeight: 40,
            ),
          ),
        ),
        if (titleType == InvoiceTitleType.company) ...[
          const SizedBox(height: RuQiSpacing.md),
          _FieldLabel('纳税人识别号', style: labelStyle, isRequired: true),
          const SizedBox(height: RuQiSpacing.xs),
          TextField(
            key: ValueKey('${widget.keyPrefix}-taxpayer'),
            controller: _taxpayerController,
            onChanged: (_) {
              if (_taxpayerError != null) {
                setState(() => _taxpayerError = null);
              }
            },
            decoration: InputDecoration(
              hintText: '请输入纳税人识别号',
              errorText: _taxpayerError,
            ),
          ),
        ],
        const SizedBox(height: RuQiSpacing.md),
        Row(
          children: [
            _FieldLabel('备注信息', style: labelStyle),
            const SizedBox(width: 4),
            Expanded(
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text('（选填，将印在发票备注栏，', style: helperStyle),
                  InkWell(
                    key: ValueKey('${widget.keyPrefix}-remark-example'),
                    onTap: _showRemarkExample,
                    borderRadius: BorderRadius.circular(3),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Text('查看示意图', style: linkStyle),
                    ),
                  ),
                  Text('）', style: helperStyle),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.xs),
        TextField(
          key: ValueKey('${widget.keyPrefix}-remark'),
          controller: _remarkController,
          inputFormatters: [
            LengthLimitingTextInputFormatter(_invoiceRemarkMaxLength),
          ],
          decoration: const InputDecoration(hintText: '请填写备注信息（选填）'),
        ),
        const SizedBox(height: RuQiSpacing.xl),
        FilledButton(
          key: ValueKey('${widget.keyPrefix}-submit'),
          onPressed: tenant == null ? null : _submit,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(42)),
          child: const Text('提交'),
        ),
      ],
    );
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _invoiceFormMaxWidth),
        child: form,
      ),
    );
  }

  void _selectTitleType(InvoiceTitleType next) {
    if (next == _titleType) return;
    setState(() {
      if (next == InvoiceTitleType.individual) {
        _companyTitleDraft = _titleController.text;
        _companyTaxpayerDraft = _taxpayerController.text;
        _titleType = InvoiceTitleType.individual;
        _invoiceType = InvoiceType.general;
        _titleController.text = '个人';
        _taxpayerController.clear();
      } else {
        _titleType = InvoiceTitleType.company;
        _titleController.text = _companyTitleDraft;
        _taxpayerController.text = _companyTaxpayerDraft;
      }
      _titleError = null;
      _taxpayerError = null;
    });
  }

  void _applySavedTitle(InvoiceRecord record) {
    _titleController.value = TextEditingValue(
      text: record.title,
      selection: TextSelection.collapsed(offset: record.title.length),
    );
    _taxpayerController.text = record.taxpayerId;
    if (_emailController.text.trim().isEmpty && record.email.isNotEmpty) {
      _emailController.text = record.email;
    }
    setState(() {
      _titleError = null;
      _taxpayerError = null;
      _emailError = null;
    });
  }

  void _submit() {
    final tenant = _applyTenant;
    final rules = widget.store.invoiceRules;
    final mode =
        _mode == InvoiceApplicationMode.consumption &&
            !rules.allowConsumptionMode
        ? InvoiceApplicationMode.recharge
        : _mode;
    final titleType =
        _titleType == InvoiceTitleType.individual && !rules.allowPersonalTitle
        ? InvoiceTitleType.company
        : _titleType;
    final invoiceType =
        _invoiceType == InvoiceType.special &&
            (!rules.allowSpecialInvoice ||
                titleType == InvoiceTitleType.individual)
        ? InvoiceType.general
        : _invoiceType;
    final amountText = _amountController.text.trim();
    final amount = int.tryParse(amountText);
    final email = _emailController.text.trim();
    final title = titleType == InvoiceTitleType.individual
        ? '个人'
        : _titleController.text.trim();
    final taxpayerId = titleType == InvoiceTitleType.company
        ? _taxpayerController.text.trim()
        : '';
    final remark = _remarkController.text.trim();
    final available = tenant == null
        ? 0
        : widget.store.availableInvoiceAmount(tenant, mode);
    final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    final taxpayerValid =
        titleType == InvoiceTitleType.individual ||
        RegExp(r'^[A-Za-z0-9]{15,20}$').hasMatch(taxpayerId);
    if (tenant == null) {
      _showMessage('请选择所属租户');
      return;
    }
    setState(() {
      _amountError = amount == null || amount <= 0
          ? '请输入大于 0 的开票金额'
          : amount > available
          ? '开票金额不能超过可开票金额 ¥ $available'
          : null;
      _emailError = email.isEmpty
          ? '请输入接收电子发票的邮箱'
          : !emailValid
          ? '请输入正确的邮箱地址'
          : null;
      _titleError = title.isEmpty ? '请输入发票抬头' : null;
      _taxpayerError = taxpayerValid ? null : '请输入 15-20 位纳税人识别号';
    });
    if (_amountError != null ||
        _emailError != null ||
        _titleError != null ||
        _taxpayerError != null) {
      return;
    }
    try {
      widget.store.applyInvoice(
        InvoiceApplicationDraft(
          tenantName: tenant,
          mode: mode,
          amount: amount!,
          email: email,
          titleType: titleType,
          invoiceType: invoiceType,
          title: title,
          taxpayerId: taxpayerId,
          remark: remark,
        ),
      );
    } on ArgumentError catch (error) {
      _showMessage(error.message?.toString() ?? '开票信息填写有误');
      return;
    } on StateError catch (error) {
      setState(() => _amountError = error.message.toString());
      return;
    }
    _amountController.clear();
    _titleController.text = titleType == InvoiceTitleType.individual
        ? '个人'
        : '';
    _taxpayerController.clear();
    _remarkController.clear();
    _companyTitleDraft = '';
    _companyTaxpayerDraft = '';
    setState(() {
      _amountError = null;
      _emailError = null;
      _titleError = null;
      _taxpayerError = null;
      _tab = widget.showTabs
          ? InvoiceCenterTab.records
          : InvoiceCenterTab.apply;
    });
    _showMessage(
      rules.requireReview ? '开票申请已提交，等待商业运营审核。' : '开票申请已提交，已进入开票流程。',
    );
    widget.onSubmitted?.call();
  }

  Future<void> _showTitleHelp() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('${widget.keyPrefix}-title-help-dialog'),
        title: const Text('如何填写发票抬头？'),
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: const Text(
            '若下拉列表中没有对应抬头，请直接填写完整的企业名称和纳税人识别号。'
            '提交开票申请后，该抬头会自动保存，下次申请时可直接选择。',
          ),
        ),
        actions: [
          TextButton(
            key: ValueKey('${widget.keyPrefix}-title-help-close'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  Future<void> _showRemarkExample() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          key: ValueKey('${widget.keyPrefix}-remark-example-dialog'),
          title: const Text('发票备注栏示意图'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '增值税电子普通发票（示意）',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              '备注栏',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: _mutedColor(theme),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Text(
                          '合同编号：HT-2026-001\n'
                          '项目名称：平台服务费\n'
                          '备注内容将显示在这里',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            height: 1.7,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  '备注信息会显示在发票备注栏中，建议填写合同编号、项目名称等必要信息，最多 $_invoiceRemarkMaxLength 字。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _mutedColor(theme),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              key: ValueKey('${widget.keyPrefix}-remark-example-close'),
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildRecords(BuildContext context) {
    final records = widget.store.invoicesFor(tenantName: _recordTenant);
    final theme = Theme.of(context);
    if (records.isEmpty) {
      return _FinanceEmptyState(
        icon: Icons.description_outlined,
        title: '暂无开票记录',
        description: '提交开票申请后，记录将显示在这里。',
      );
    }
    final flex = widget.showTenantSelector
        ? const [14, 13, 7, 8, 20, 9, 9, 13]
        : const [16, 15, 8, 10, 24, 10, 12];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final minWidth = widget.showTenantSelector ? 920.0 : 760.0;
            final tableWidth = constraints.maxWidth < minWidth
                ? minWidth
                : constraints.maxWidth;
            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: tableWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _FinanceTableHeader(
                      flex: flex,
                      labels: widget.showTenantSelector
                          ? const [
                              '发票号',
                              '所属租户',
                              '申请时间',
                              '金额',
                              '发票抬头',
                              '开票类型',
                              '开票状态',
                              '操作',
                            ]
                          : const [
                              '发票号',
                              '申请时间',
                              '金额',
                              '开票类型',
                              '发票抬头',
                              '开票状态',
                              '操作',
                            ],
                    ),
                    for (final (index, record) in records.indexed)
                      _FinanceTableRow(
                        key: ValueKey(
                          '${widget.keyPrefix}-record-${record.id}',
                        ),
                        flex: flex,
                        showDivider: index != records.length - 1,
                        cells: [
                          _EllipsisText(record.id, maxLines: 2),
                          if (widget.showTenantSelector)
                            _EllipsisText(record.tenantName),
                          _EllipsisText(record.appliedAt, maxLines: 2),
                          Text('¥ ${record.amount}'),
                          _EllipsisText(record.title, maxLines: 2),
                          _EllipsisText(record.invoiceType.shortLabel),
                          _FinanceStatus(
                            label: record.status,
                            color: switch (record.status) {
                              InvoiceStatus.pending => _warningColor(theme),
                              InvoiceStatus.processing => _warningColor(theme),
                              InvoiceStatus.completed => _successColor(theme),
                              InvoiceStatus.rejected => theme.colorScheme.error,
                              _ => _mutedColor(theme),
                            },
                          ),
                          _RecordActions(
                            keyPrefix: widget.keyPrefix,
                            record: record,
                            onDownload: () => _download(record),
                            onVoid: () => _confirmVoid(record),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          },
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.lg,
            vertical: RuQiSpacing.sm,
          ),
          child: Text(
            '共 ${records.length} 条开票记录',
            style: theme.textTheme.bodySmall?.copyWith(
              color: _mutedColor(theme),
            ),
          ),
        ),
      ],
    );
  }

  void _download(InvoiceRecord record) {
    _showMessage('发票 ${record.id} 已开始下载（演示）');
  }

  Future<void> _confirmVoid(InvoiceRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('作废发票'),
        content: Text('作废后该发票不可恢复，对应开票额度将释放。确认作废 ${record.id} 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: ValueKey('${widget.keyPrefix}-confirm-void'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确认作废'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      widget.store.voidInvoice(record.id);
      _showMessage('发票 ${record.id} 已作废');
    }
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

/// 退款管理面板：申请退款与历史退款申请。
class RefundCenterPanel extends StatefulWidget {
  const RefundCenterPanel({
    super.key,
    required this.store,
    this.tenantName,
    this.tenantNames = const [],
    this.initialTenant,
    this.showTenantSelector = false,
    this.initialTab = RefundCenterTab.apply,
    this.showTabs = true,
    this.onSubmitted,
    this.keyPrefix = 'refund',
  });

  final BillingInvoiceStore store;
  final String? tenantName;
  final List<String> tenantNames;
  final String? initialTenant;
  final bool showTenantSelector;
  final RefundCenterTab initialTab;
  final bool showTabs;
  final VoidCallback? onSubmitted;
  final String keyPrefix;

  @override
  State<RefundCenterPanel> createState() => _RefundCenterPanelState();
}

class _RefundCenterPanelState extends State<RefundCenterPanel> {
  final _reasonController = TextEditingController();

  RefundCenterTab _tab = RefundCenterTab.apply;
  String? _selectedTenant;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _selectedTenant = _initialTenant();
  }

  @override
  void didUpdateWidget(covariant RefundCenterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tenantName != widget.tenantName ||
        oldWidget.initialTenant != widget.initialTenant) {
      _selectedTenant = _initialTenant();
    }
    if (oldWidget.initialTab != widget.initialTab) {
      _tab = widget.initialTab;
    }
  }

  String? _initialTenant() {
    if (widget.tenantName != null) return widget.tenantName;
    if (widget.initialTenant != null) return widget.initialTenant;
    if (widget.showTenantSelector && widget.tenantNames.isNotEmpty) {
      return widget.tenantNames.first;
    }
    return null;
  }

  String? get _scopeTenant {
    if (widget.tenantName != null) return widget.tenantName;
    return widget.showTenantSelector ? _selectedTenant : null;
  }

  bool get _showTenant => widget.showTenantSelector && _scopeTenant == null;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => _FinancePanel(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context),
            const SizedBox(height: RuQiSpacing.lg),
            if (_tab == RefundCenterTab.apply)
              _buildApplyPanel(context)
            else
              _buildHistoryPanel(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final tabs = widget.showTabs
        ? RuQiSegmentedTabs<RefundCenterTab>(
            items: const [
              (RefundCenterTab.apply, '申请退款'),
              (RefundCenterTab.history, '历史退款申请'),
            ],
            selected: _tab,
            onChanged: _switchTab,
            itemKey: (value) =>
                ValueKey('${widget.keyPrefix}-tab-${value.name}'),
          )
        : null;
    if (!widget.showTenantSelector) return tabs ?? const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final selector = _TenantDropdown(
          key: ValueKey('${widget.keyPrefix}-tenant'),
          keyPrefix: '${widget.keyPrefix}-tenant',
          value: _selectedTenant ?? _allTenantsValue,
          tenantNames: widget.tenantNames,
          allowAll: _tab == RefundCenterTab.history,
          onChanged: (value) {
            setState(() {
              _selectedTenant = value == _allTenantsValue ? null : value;
            });
          },
        );
        if (tabs == null) {
          return Align(alignment: Alignment.centerLeft, child: selector);
        }
        if (constraints.maxWidth < 620) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              tabs,
              const SizedBox(height: RuQiSpacing.sm),
              selector,
            ],
          );
        }
        return Row(children: [tabs, const Spacer(), selector]);
      },
    );
  }

  void _switchTab(RefundCenterTab next) {
    setState(() {
      _tab = next;
      if (next == RefundCenterTab.apply &&
          widget.showTenantSelector &&
          _selectedTenant == null &&
          widget.tenantNames.isNotEmpty) {
        _selectedTenant = widget.tenantNames.first;
      }
    });
  }

  Widget _buildApplyPanel(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      color: theme.colorScheme.onSurface,
      fontWeight: FontWeight.w600,
    );
    final tenant = _scopeTenant;
    final paymentDisabled = !widget.store.paymentRules.allowRefund;
    final available = paymentDisabled || tenant == null
        ? 0
        : widget.store.refundableAmount(tenant);
    final hasPending = tenant != null && widget.store.hasPendingRefund(tenant);
    final canSubmit =
        !paymentDisabled && tenant != null && !hasPending && available > 0;
    final unavailableHint = paymentDisabled
        ? '当前支付规则未开启退款'
        : tenant == null && widget.showTenantSelector
        ? '请先选择具体客户，再提交退款申请'
        : hasPending
        ? '当前账号已有一笔处理中的退款申请，请等待处理完成'
        : available <= 0
        ? '当前账号暂无可退款金额'
        : null;

    return Column(
      key: ValueKey('${widget.keyPrefix}-apply-panel'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('提示', style: labelStyle),
        const SizedBox(height: RuQiSpacing.xs),
        _refundRuleLine(context, 1, const [
          TextSpan(
            text: '未消耗且未开具发票的充值余额，支持全额退款（人民币最小退款金额 0.01 元，美元最小退款金额 1 美元）',
          ),
        ]),
        _refundRuleLine(context, 2, const [
          TextSpan(text: '已消耗金额不支持退款；已开票未消耗金额，前往开票记录页作废发票后再申请退款'),
        ]),
        _refundRuleLine(context, 3, [
          const TextSpan(text: '对公汇款暂不支持在线申请退款，如有需要请 '),
          _refundContactSpan(
            context,
            key: '${widget.keyPrefix}-contact-corporate',
          ),
        ]),
        _refundRuleLine(context, 4, [
          const TextSpan(
            text: '微信、支付宝超过 12 个月的订单不支持退款；PayPal 超过 180 天的订单不支持在线申请退款，如有需要请 ',
          ),
          _refundContactSpan(
            context,
            key: '${widget.keyPrefix}-contact-paypal',
          ),
        ]),
        _refundRuleLine(context, 5, const [
          TextSpan(text: '计费可能存在延迟，可退款金额为预估金额，实际退款金额以到账金额为准'),
        ]),
        _refundRuleLine(context, 6, [
          TextSpan(
            text:
                '如退款申请通过，一般会在 ${widget.store.paymentRules.refundProcessingDays} 个工作日内原路退回',
          ),
        ]),
        _refundRuleLine(context, 7, const [
          TextSpan(text: '一个账号仅可存在一笔处理中的退款申请'),
        ]),
        const SizedBox(height: RuQiSpacing.lg),
        Text('当前可退款金额', style: labelStyle),
        const SizedBox(height: 4),
        Text(
          '¥ $available',
          key: ValueKey('${widget.keyPrefix}-available-amount'),
          style: theme.textTheme.headlineMedium?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (unavailableHint != null) ...[
          const SizedBox(height: 4),
          Text(
            unavailableHint,
            key: ValueKey('${widget.keyPrefix}-submit-hint'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: hasPending ? _warningColor(theme) : _mutedColor(theme),
            ),
          ),
        ],
        const SizedBox(height: RuQiSpacing.lg),
        Text('退款理由（选填）', style: labelStyle),
        const SizedBox(height: RuQiSpacing.xs),
        TextField(
          key: ValueKey('${widget.keyPrefix}-reason'),
          controller: _reasonController,
          keyboardType: TextInputType.multiline,
          minLines: 4,
          maxLines: 5,
          inputFormatters: [
            LengthLimitingTextInputFormatter(_refundReasonMaxLength),
          ],
          decoration: const InputDecoration(hintText: '请输入退款理由'),
        ),
        const SizedBox(height: RuQiSpacing.md),
        FilledButton(
          key: ValueKey('${widget.keyPrefix}-submit'),
          onPressed: canSubmit ? _submitRefund : null,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(42)),
          child: const Text('提交'),
        ),
      ],
    );
  }

  Widget _refundRuleLine(
    BuildContext context,
    int index,
    List<InlineSpan> spans,
  ) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$index. '),
            ...spans,
          ],
        ),
        style: theme.textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          color: theme.colorScheme.onSurface,
          height: 1.55,
        ),
      ),
    );
  }

  InlineSpan _refundContactSpan(BuildContext context, {required String key}) {
    final theme = Theme.of(context);
    final infoColor =
        theme.extension<RuQiThemeExtension>()?.info ??
        theme.colorScheme.primary;
    return WidgetSpan(
      alignment: PlaceholderAlignment.baseline,
      baseline: TextBaseline.alphabetic,
      child: InkWell(
        key: ValueKey(key),
        onTap: _showContact,
        borderRadius: BorderRadius.circular(3),
        child: Text(
          '联系我们',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 13,
            color: infoColor,
            fontWeight: FontWeight.w600,
            height: 1.55,
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryPanel(BuildContext context) {
    final theme = Theme.of(context);
    final infoColor =
        theme.extension<RuQiThemeExtension>()?.info ??
        theme.colorScheme.primary;
    final tenant = _scopeTenant;
    final showTenant = _showTenant;
    final records = widget.store.refundRequestsFor(tenantName: tenant);
    final flex = showTenant
        ? const [22, 18, 20, 12, 12, 16]
        : const [23, 22, 16, 16, 23];
    final labels = showTenant
        ? const ['退款ID', '所属租户', '申请时间', '应退金额', '实退金额', '退款状态']
        : const ['退款ID', '申请时间', '应退金额', '实退金额', '退款状态'];
    return _FinancePanel(
      padding: EdgeInsets.zero,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final minWidth = showTenant ? 760.0 : 640.0;
          final tableWidth = constraints.maxWidth < minWidth
              ? minWidth
              : constraints.maxWidth;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: tableWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _FinanceTableHeader(flex: flex, labels: labels),
                  if (records.isEmpty)
                    SizedBox(
                      height: 280,
                      child: Center(
                        child: Text(
                          '暂无退款记录',
                          key: ValueKey('${widget.keyPrefix}-empty-history'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: _mutedColor(theme),
                          ),
                        ),
                      ),
                    )
                  else
                    for (var index = 0; index < records.length; index++)
                      _FinanceTableRow(
                        key: ValueKey(
                          '${widget.keyPrefix}-record-${records[index].id}',
                        ),
                        flex: flex,
                        showDivider: index != records.length - 1,
                        cells: [
                          _EllipsisText(records[index].id, maxLines: 2),
                          if (showTenant)
                            _EllipsisText(
                              records[index].tenantName,
                              maxLines: 2,
                            ),
                          _EllipsisText(records[index].appliedAt, maxLines: 2),
                          Text('¥ ${records[index].amount}'),
                          Text(
                            records[index].actualAmount == 0
                                ? '—'
                                : '¥ ${records[index].actualAmount}',
                          ),
                          _FinanceStatus(
                            label: records[index].status,
                            color: switch (records[index].status) {
                              RefundRequestStatus.completed => _successColor(
                                theme,
                              ),
                              RefundRequestStatus.rejected =>
                                theme.colorScheme.error,
                              RefundRequestStatus.processing => infoColor,
                              _ => _warningColor(theme),
                            },
                          ),
                        ],
                      ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _submitRefund() {
    final tenant = _scopeTenant;
    if (tenant == null) {
      _showMessage('请先选择具体客户');
      return;
    }
    try {
      final request = widget.store.requestRefund(
        tenantName: tenant,
        reason: _reasonController.text,
      );
      _reasonController.clear();
      if (widget.showTabs) {
        setState(() => _tab = RefundCenterTab.history);
      }
      _showMessage('退款申请已提交，等待商业运营审核。申请号 ${request.id}');
      widget.onSubmitted?.call();
    } on StateError catch (error) {
      _showMessage(error.message.toString());
    }
  }

  Future<void> _showContact() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: ValueKey('${widget.keyPrefix}-contact-dialog'),
        title: const Text('联系商业运营'),
        content: const Text('如需人工协助退款，请联系所属客户经理或平台商业运营。'),
        actions: [
          TextButton(
            key: ValueKey('${widget.keyPrefix}-contact-close'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('知道了'),
          ),
        ],
      ),
    );
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }
}

class _RecordActions extends StatelessWidget {
  const _RecordActions({
    required this.keyPrefix,
    required this.record,
    required this.onDownload,
    required this.onVoid,
  });

  final String keyPrefix;
  final InvoiceRecord record;
  final VoidCallback onDownload;
  final VoidCallback onVoid;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (record.isRejected) {
      return _RowAction(
        key: ValueKey('$keyPrefix-reason-${record.id}'),
        icon: Icons.info_outline_rounded,
        label: '查看原因',
        onTap: () => _showRejectReason(context),
      );
    }
    if (!record.canDownload && !record.canVoid) {
      return Text(
        '—',
        style: theme.textTheme.bodySmall?.copyWith(color: _mutedColor(theme)),
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 4,
      children: [
        if (record.canDownload)
          _RowAction(
            key: ValueKey('$keyPrefix-download-${record.id}'),
            icon: Icons.download_outlined,
            label: '下载',
            onTap: onDownload,
          ),
        if (record.canVoid)
          _RowAction(
            key: ValueKey('$keyPrefix-void-${record.id}'),
            icon: Icons.close,
            label: '作废',
            onTap: onVoid,
          ),
      ],
    );
  }

  void _showRejectReason(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: const Text('驳回原因'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.id} · ${record.tenantName}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: _mutedColor(theme),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  record.reviewNote.isEmpty
                      ? '商业运营未填写驳回原因，请联系平台运营确认。'
                      : record.reviewNote,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('关闭'),
            ),
          ],
        );
      },
    );
  }
}

class _RowAction extends StatelessWidget {
  const _RowAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 3),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TenantDropdown extends StatelessWidget {
  const _TenantDropdown({
    super.key,
    required this.keyPrefix,
    required this.value,
    required this.tenantNames,
    required this.allowAll,
    required this.onChanged,
  });

  final String keyPrefix;
  final String value;
  final List<String> tenantNames;
  final bool allowAll;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final options = [if (allowAll) _allTenantsValue, ...tenantNames];
    return RuQiSearchSelect<String>(
      keyPrefix: keyPrefix,
      value: options.contains(value)
          ? value
          : options.firstOrNull ?? _allTenantsValue,
      options: [
        for (final option in options)
          RuQiSelectOption(
            value: option,
            label: option == _allTenantsValue ? _allTenantsLabel : option,
          ),
      ],
      label: '所属租户',
      hintText: '搜索租户',
      emptyText: '暂无客户',
      width: 220,
      menuWidth: 260,
      onChanged: (next) {
        if (next != null) onChanged(next);
      },
    );
  }
}

class _InvoiceTitlePicker extends StatelessWidget {
  const _InvoiceTitlePicker({
    super.key,
    required this.keyPrefix,
    required this.records,
    required this.onSelected,
  });

  final String keyPrefix;
  final List<InvoiceRecord> records;
  final ValueChanged<InvoiceRecord> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PopupMenuButton<String>(
      tooltip: records.isEmpty ? '暂无已保存抬头' : '选择已保存的发票抬头',
      enabled: records.isNotEmpty,
      padding: EdgeInsets.zero,
      icon: const Icon(Icons.expand_more, size: 20),
      onSelected: (title) {
        final record = records.firstWhere((item) => item.title == title);
        onSelected(record);
      },
      itemBuilder: (context) {
        if (records.isEmpty) {
          return [
            PopupMenuItem<String>(
              key: ValueKey('$keyPrefix-title-option-empty'),
              enabled: false,
              child: Text(
                '暂无已保存抬头',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _mutedColor(theme),
                ),
              ),
            ),
          ];
        }
        return [
          for (final record in records)
            PopupMenuItem<String>(
              key: ValueKey('$keyPrefix-title-option-${record.id}'),
              value: record.title,
              height: 54,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.taxpayerId,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _mutedColor(theme),
                    ),
                  ),
                ],
              ),
            ),
        ];
      },
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text, {this.style, this.isRequired = false});

  final String text;
  final TextStyle? style;
  final bool isRequired;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text.rich(
      TextSpan(
        children: [
          if (isRequired)
            TextSpan(
              text: '* ',
              style: TextStyle(color: theme.colorScheme.error),
            ),
          TextSpan(text: text),
        ],
      ),
      style: style ?? theme.textTheme.bodySmall,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _FinancePanel extends StatelessWidget {
  const _FinancePanel({
    required this.child,
    this.padding = const EdgeInsets.all(RuQiSpacing.lg),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? theme.colorScheme.surfaceContainerLow
            : theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: child,
    );
  }
}

class _FinanceTableHeader extends StatelessWidget {
  const _FinanceTableHeader({
    required this.flex,
    required this.labels,
    this.leading,
  });

  final List<int> flex;
  final List<String> labels;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.sm,
      ),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          if (leading != null)
            Expanded(
              flex: flex.first,
              child: Align(alignment: Alignment.centerLeft, child: leading),
            ),
          for (var index = 0; index < labels.length; index++)
            Expanded(
              flex: flex[index + (leading == null ? 0 : 1)],
              child: Text(
                labels[index],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FinanceTableRow extends StatelessWidget {
  const _FinanceTableRow({
    super.key,
    required this.flex,
    required this.cells,
    this.showDivider = true,
  });

  final List<int> flex;
  final List<Widget> cells;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: 10,
      ),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            )
          : null,
      child: Row(
        children: [
          for (var index = 0; index < cells.length; index++)
            Expanded(
              flex: flex[index],
              child: Align(
                alignment: Alignment.centerLeft,
                child: cells[index],
              ),
            ),
        ],
      ),
    );
  }
}

class _FinanceStatus extends StatelessWidget {
  const _FinanceStatus({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class _EllipsisText extends StatelessWidget {
  const _EllipsisText(this.text, {this.maxLines = 1});

  final String text;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Text(text, maxLines: maxLines, overflow: TextOverflow.ellipsis);
  }
}

class _FinanceEmptyState extends StatelessWidget {
  const _FinanceEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 56),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: RuQiSpacing.md),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: RuQiSpacing.xs),
          Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: _mutedColor(theme),
            ),
          ),
        ],
      ),
    );
  }
}

Color _successColor(ThemeData theme) {
  return theme.extension<RuQiThemeExtension>()?.success ??
      const Color(0xFF16A34A);
}

Color _warningColor(ThemeData theme) {
  return theme.extension<RuQiThemeExtension>()?.warning ??
      const Color(0xFFD97706);
}

Color _mutedColor(ThemeData theme) {
  return theme.extension<RuQiThemeExtension>()?.inkMuted ??
      theme.colorScheme.onSurfaceVariant;
}
