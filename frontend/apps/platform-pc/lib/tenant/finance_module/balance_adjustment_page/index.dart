import 'dart:math' as math;

import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// 余额调整（运营后台）——特殊场景下调整租户余额并生成完整调整单与流水。
class BalanceAdjustmentPage extends StatelessWidget {
  const BalanceAdjustmentPage({
    super.key,
    required this.store,
    this.initialAdjust = false,
  });

  final OperationsStore store;
  final bool initialAdjust;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('余额调整')),
      body: BalanceAdjustmentBody(store: store, initialAdjust: initialAdjust),
    );
  }
}

/// 余额调整正文（供商业运营控制台内嵌展示）。
class BalanceAdjustmentBody extends StatefulWidget {
  const BalanceAdjustmentBody({
    super.key,
    required this.store,
    this.initialAdjust = false,
  });

  final OperationsStore store;
  final bool initialAdjust;

  @override
  State<BalanceAdjustmentBody> createState() => _BalanceAdjustmentBodyState();
}

class _BalanceAdjustmentBodyState extends State<BalanceAdjustmentBody> {
  final _searchController = TextEditingController();
  final _amountController = TextEditingController();
  final _applicationController = TextEditingController(text: '租户空间');
  final _referenceController = TextEditingController();
  final _reasonController = TextEditingController();
  final _remarkController = TextEditingController();

  late bool _adjusting;
  late String _selectedTenant;
  BalanceAdjustmentDirection _direction = BalanceAdjustmentDirection.increase;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _adjusting = widget.initialAdjust;
    _selectedTenant = widget.store.billingStore.tenantNames.firstOrNull ?? '';
  }

  @override
  void dispose() {
    _searchController.dispose();
    _amountController.dispose();
    _applicationController.dispose();
    _referenceController.dispose();
    _reasonController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  int get _amount => int.tryParse(_amountController.text.trim()) ?? 0;

  int get _currentBalance {
    if (_selectedTenant.isEmpty) return 0;
    return widget.store.billingStore.accountBalance(_selectedTenant);
  }

  int get _adjustedBalance {
    if (_direction == BalanceAdjustmentDirection.increase) {
      return _currentBalance + _amount;
    }
    final remaining = _currentBalance - _amount;
    return remaining < 0 ? 0 : remaining;
  }

  bool get _exceedsCurrentBalance {
    return _direction == BalanceAdjustmentDirection.decrease &&
        _amount > _currentBalance;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store.billingStore,
      builder: (context, _) {
        return _adjusting ? _buildAdjustView(context) : _buildRecordsView();
      },
    );
  }

  Widget _buildRecordsView() {
    final records = widget.store.billingStore.balanceAdjustmentsFor(
      query: _query,
    );
    final increased = records
        .where((record) => record.increasesBalance)
        .fold(0, (total, record) => total + record.amount);
    final decreased = records
        .where((record) => !record.increasesBalance)
        .fold(0, (total, record) => total + record.amount);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '余额调整',
            description:
                '仅用于特殊对账、补偿或更正场景。每次调整都会生成正式余额调整单并同步写入客户余额流水；调减金额不得超过当前可用余额。',
            actions: [
              AccountPrimaryButton(
                key: const ValueKey('balance-adjustment-open'),
                label: '发起调整',
                icon: Icons.edit_outlined,
                onPressed: () => setState(() => _adjusting = true),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Wrap(
            spacing: RuQiSpacing.md,
            runSpacing: RuQiSpacing.md,
            children: [
              ReviewMetricCard(
                label: '调整单数',
                value: '${records.length}',
                note: '当前筛选范围内的余额调整单',
                highlight: records.isNotEmpty,
              ),
              ReviewMetricCard(
                label: '累计调增',
                value: '+ ¥ $increased',
                note: '增加租户账户余额',
              ),
              ReviewMetricCard(
                label: '累计调减',
                value: '- ¥ $decreased',
                note: '减少租户账户余额',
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
                        title: '余额调整单',
                        description: '共 ${records.length} 条 · 调整单与余额流水通过调整编号关联',
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      SizedBox(
                        width: 360,
                        child: RuQiSearchField(
                          key: const ValueKey('balance-adjustment-search'),
                          hintText: '搜索调整编号、客户、审批单号或原因',
                          controller: _searchController,
                          onChanged: (value) =>
                              setState(() => _query = value.trim()),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                if (records.isEmpty)
                  const AccountEmptyState(
                    icon: Icons.tune_rounded,
                    title: '暂无余额调整单',
                    description: '特殊情况下发起余额调整后，调整单和对应余额流水会显示在这里。',
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final tableWidth = math.max(constraints.maxWidth, 1840.0);
                      const flex = [15, 13, 7, 10, 9, 9, 9, 17, 16, 12, 9, 13];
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
                                  '调整编号',
                                  '所属客户',
                                  '方向',
                                  '所属应用',
                                  '调整前余额',
                                  '调整金额',
                                  '调整后余额',
                                  '调整原因',
                                  '备注',
                                  '审批单号',
                                  '操作人',
                                  '调整时间',
                                ],
                              ),
                              for (
                                var index = 0;
                                index < records.length;
                                index++
                              )
                                _AdjustmentRow(
                                  key: ValueKey(
                                    'balance-adjustment-row-${records[index].id}',
                                  ),
                                  record: records[index],
                                  flex: flex,
                                  showDivider: index != records.length - 1,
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
  }

  Widget _buildAdjustView(BuildContext context) {
    final theme = Theme.of(context);
    final tenants = widget.store.billingStore.tenantNames;
    final selectedTenant = tenants.contains(_selectedTenant)
        ? _selectedTenant
        : tenants.firstOrNull ?? '';
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                key: const ValueKey('balance-adjustment-back'),
                tooltip: '返回余额调整',
                onPressed: () => setState(() => _adjusting = false),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              const Expanded(
                child: AccountPageHeader(
                  title: '发起余额调整',
                  description:
                      '选择客户并填写调整金额、原因及审批依据。提交后同时生成余额调整单和余额流水，确保账实一致、可追溯。',
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: AccountPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: RuQiSpacing.md,
                    runSpacing: RuQiSpacing.md,
                    children: [
                      RuQiSearchSelect<String>(
                        key: const ValueKey('balance-adjustment-tenant'),
                        keyPrefix: 'balance-adjustment-tenant',
                        value: selectedTenant,
                        options: [
                          for (final tenant in tenants)
                            RuQiSelectOption(value: tenant, label: tenant),
                        ],
                        label: '所属客户',
                        hintText: '搜索客户名称',
                        emptyText: '暂无客户',
                        width: 300,
                        menuWidth: 320,
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() => _selectedTenant = value);
                        },
                      ),
                      SizedBox(
                        width: 180,
                        child: RuQiSelectField<BalanceAdjustmentDirection>(
                          key: const ValueKey('balance-adjustment-direction'),
                          value: _direction,
                          label: '调整方向',
                          isRequired: true,
                          options: [
                            for (final direction
                                in BalanceAdjustmentDirection.values)
                              RuQiSelectOption(
                                value: direction,
                                label: direction.label,
                              ),
                          ],
                          onChanged: (value) {
                            if (value == null) return;
                            setState(() => _direction = value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  Wrap(
                    spacing: RuQiSpacing.md,
                    runSpacing: RuQiSpacing.md,
                    children: [
                      SizedBox(
                        width: 260,
                        child: RuQiTextField(
                          key: const ValueKey('balance-adjustment-amount'),
                          controller: _amountController,
                          label: '调整金额（元）',
                          isRequired: true,
                          hintText: '请输入大于 0 的金额',
                          keyboardType: TextInputType.number,
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                      SizedBox(
                        width: 300,
                        child: RuQiTextField(
                          key: const ValueKey('balance-adjustment-application'),
                          controller: _applicationController,
                          label: '所属应用',
                          isRequired: true,
                          hintText: '例如：租户空间',
                        ),
                      ),
                      SizedBox(
                        width: 260,
                        child: RuQiTextField(
                          key: const ValueKey('balance-adjustment-reference'),
                          controller: _referenceController,
                          label: '审批单号',
                          isRequired: true,
                          hintText: '例如：ADJ-2026-001',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  RuQiTextField(
                    key: const ValueKey('balance-adjustment-reason'),
                    controller: _reasonController,
                    label: '调整原因',
                    isRequired: true,
                    hintText: '说明需要调整余额的具体业务原因',
                    maxLines: 2,
                    maxLength: 200,
                  ),
                  const SizedBox(height: RuQiSpacing.xs),
                  RuQiTextField(
                    key: const ValueKey('balance-adjustment-remark'),
                    controller: _remarkController,
                    label: '备注',
                    hintText: '补充说明，可选',
                    maxLines: 2,
                    maxLength: 200,
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(RuQiSpacing.md),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _exceedsCurrentBalance
                            ? theme.colorScheme.error
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Wrap(
                      spacing: 32,
                      runSpacing: RuQiSpacing.sm,
                      children: [
                        _AdjustmentPreviewItem(
                          label: '当前可用余额',
                          value: '¥ $_currentBalance',
                        ),
                        _AdjustmentPreviewItem(
                          label: '本次调整',
                          value:
                              '${_direction.increasesBalance ? '+' : '-'} ¥ $_amount',
                          color: _direction.increasesBalance
                              ? accountGreen
                              : theme.colorScheme.error,
                        ),
                        _AdjustmentPreviewItem(
                          label: '调整后余额',
                          value: '¥ $_adjustedBalance',
                          color: context.accountPrimary,
                        ),
                      ],
                    ),
                  ),
                  if (_exceedsCurrentBalance) ...[
                    const SizedBox(height: RuQiSpacing.sm),
                    Text(
                      '调减金额不能超过当前可用余额 ¥ $_currentBalance',
                      key: const ValueKey('balance-adjustment-balance-error'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: RuQiSpacing.lg),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Wrap(
                      spacing: RuQiSpacing.sm,
                      children: [
                        AccountOutlineButton(
                          key: const ValueKey('balance-adjustment-cancel'),
                          label: '取消',
                          onPressed: () => setState(() => _adjusting = false),
                        ),
                        AccountPrimaryButton(
                          key: const ValueKey('balance-adjustment-submit'),
                          label: '提交调整',
                          icon: Icons.check_circle_outline_rounded,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final tenant = _selectedTenant.trim();
    final amount = _amount;
    final application = _applicationController.text.trim();
    final referenceNo = _referenceController.text.trim();
    final reason = _reasonController.text.trim();
    if (tenant.isEmpty) {
      showAccountToast(context, '请选择所属客户');
      return;
    }
    if (amount <= 0) {
      showAccountToast(context, '请输入大于 0 的调整金额');
      return;
    }
    if (application.isEmpty) {
      showAccountToast(context, '请输入所属应用');
      return;
    }
    if (referenceNo.isEmpty) {
      showAccountToast(context, '请输入审批单号');
      return;
    }
    if (reason.isEmpty) {
      showAccountToast(context, '请输入调整原因');
      return;
    }
    if (_exceedsCurrentBalance) {
      showAccountToast(context, '调减金额不能超过当前可用余额 ¥ $_currentBalance');
      return;
    }

    final confirmed = await showAccountConfirmDialog(
      context,
      title: '确认余额调整',
      message:
          '$tenant 的余额将${_direction.label} ¥ $amount，'
          '调整后余额为 ¥ $_adjustedBalance。'
          '提交后将生成余额调整单并同步写入客户余额流水。',
      confirmLabel: '确认调整',
      danger: !_direction.increasesBalance,
    );
    if (!confirmed || !mounted) return;

    try {
      final record = widget.store.billingStore.submitBalanceAdjustment(
        tenantName: tenant,
        direction: _direction,
        amount: amount,
        reason: reason,
        referenceNo: referenceNo,
        applicationName: application,
        remark: _remarkController.text,
      );
      if (!mounted) return;
      setState(() {
        _adjusting = false;
        _amountController.clear();
        _applicationController.text = '租户空间';
        _referenceController.clear();
        _reasonController.clear();
        _remarkController.clear();
        _direction = BalanceAdjustmentDirection.increase;
      });
      showAccountToast(context, '余额调整成功，已生成调整单 ${record.id} 和余额流水');
    } on ArgumentError catch (error) {
      showAccountToast(context, error.message?.toString() ?? '余额调整参数不正确');
    } on StateError catch (error) {
      showAccountToast(context, error.message);
    }
  }
}

class _AdjustmentRow extends StatelessWidget {
  const _AdjustmentRow({
    super.key,
    required this.record,
    required this.flex,
    required this.showDivider,
  });

  final BalanceAdjustmentRecord record;
  final List<int> flex;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = record.increasesBalance
        ? accountGreen
        : theme.colorScheme.error;
    return AccountTableRow(
      flex: flex,
      showDivider: showDivider,
      cells: [
        Text(record.id, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(record.tenantName, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(
          record.direction.label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: accent,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          record.applicationName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text('¥ ${record.balanceBefore}'),
        Text(
          '${record.increasesBalance ? '+' : '-'} ¥ ${record.amount}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: accent,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Text('¥ ${record.balanceAfter}'),
        Text(record.reason, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(
          record.remark.isEmpty ? '—' : record.remark,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        Text(record.referenceNo, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(record.operatorName, maxLines: 2, overflow: TextOverflow.ellipsis),
        Text(record.adjustedAt, maxLines: 2, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class _AdjustmentPreviewItem extends StatelessWidget {
  const _AdjustmentPreviewItem({
    required this.label,
    required this.value,
    this.color,
  });

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color ?? theme.colorScheme.onSurface,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
