import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'currency_edit_modal.dart';
import 'currency_models.dart';
import 'currency_toast.dart';
import 'delete_confirm_dialog.dart';

const _currencyCheckboxWidth = 44.0;
const _currencyNameWidth = 180.0;
const _currencyCodeWidth = 90.0;
const _currencySymbolWidth = 80.0;
const _currencyDecimalsWidth = 72.0;
const _currencyFloatWidth = 100.0;
const _currencySiteRateWidth = 110.0;
const _currencyLiveRateWidth = 150.0;
const _currencyBaseWidth = 90.0;
const _currencyStatusWidth = 90.0;
const _currencyActionsWidth = 70.0;
const _currencyTableMinWidth =
    _currencyCheckboxWidth +
    _currencyNameWidth +
    _currencyCodeWidth +
    _currencySymbolWidth +
    _currencyDecimalsWidth +
    _currencyFloatWidth +
    _currencySiteRateWidth +
    _currencyLiveRateWidth +
    _currencyBaseWidth +
    _currencyStatusWidth +
    _currencyActionsWidth +
    64;

/// 基础-货币：支持筛选、多选、汇率模式与完整货币资料维护。
class CurrencyBody extends StatefulWidget {
  const CurrencyBody({super.key});

  @override
  State<CurrencyBody> createState() => _CurrencyBodyState();
}

class _CurrencyBodyState extends State<CurrencyBody> {
  late List<Currency> _currencies;
  final Set<String> _selected = {};
  String _nameQuery = '';
  String _codeQuery = '';
  String _symbolQuery = '';
  String _status = '启用中';

  @override
  void initState() {
    super.initState();
    _currencies = [...currencies];
  }

  List<Currency> get _visibleCurrencies {
    return [
      for (final currency in _currencies)
        if ((_status == '启用中' ? currency.enabled : !currency.enabled) &&
            _matchesText([currency.zhName, currency.enName], _nameQuery) &&
            _matchesText([currency.code], _codeQuery) &&
            _matchesText([currency.symbol], _symbolQuery))
          currency,
    ];
  }

  bool _matchesText(List<String> values, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return values.any((value) => value.toLowerCase().contains(normalized));
  }

  void _toggle(String code) {
    setState(() {
      if (!_selected.remove(code)) _selected.add(code);
    });
  }

  void _toggleAll(List<Currency> rows) {
    setState(() {
      final codes = rows.map((currency) => currency.code).toSet();
      if (codes.isNotEmpty && codes.every(_selected.contains)) {
        _selected.removeAll(codes);
      } else {
        _selected.addAll(codes);
      }
    });
  }

  Future<void> _addCurrency() async {
    final created = await showCurrencyEditPanel(context);
    if (created == null || !mounted) return;
    setState(() => _currencies.add(created));
    showCurrencyToast(context, '货币已添加');
  }

  Future<void> _editCurrency(Currency currency) async {
    final updated = await showCurrencyEditPanel(context, currency: currency);
    if (updated == null || !mounted) return;
    setState(() {
      final index = _currencies.indexWhere(
        (item) => item.code == currency.code,
      );
      if (index >= 0) _currencies[index] = updated;
    });
    showCurrencyToast(context, '货币资料已保存');
  }

  Future<void> _editSelected() async {
    final selected = _currencies.where(
      (currency) => _selected.contains(currency.code),
    );
    if (selected.length != 1) {
      showCurrencyToast(context, '请选择一条货币记录进行编辑');
      return;
    }
    await _editCurrency(selected.first);
  }

  void _setSelectedEnabled(bool enabled) {
    if (_selected.isEmpty) {
      showCurrencyToast(context, '请先选择货币');
      return;
    }
    setState(() {
      _currencies = [
        for (final currency in _currencies)
          _selected.contains(currency.code)
              ? currency.copyWith(enabled: enabled)
              : currency,
      ];
    });
    showCurrencyToast(
      context,
      enabled ? '已启用 ${_selected.length} 个货币' : '已停用 ${_selected.length} 个货币',
    );
  }

  Future<void> _deleteCurrency(Currency currency) async {
    final confirmed = await showCurrencyDeleteConfirm(context, currency);
    if (confirmed != true || !mounted) return;
    setState(() {
      _currencies.removeWhere((item) => item.code == currency.code);
      _selected.remove(currency.code);
    });
    showCurrencyToast(context, '已删除 ${currency.zhName}');
  }

  Future<void> _deleteSelected() async {
    if (_selected.isEmpty) {
      showCurrencyToast(context, '请先选择货币');
      return;
    }
    final currency = _currencies.firstWhere(
      (item) => _selected.contains(item.code),
    );
    final confirmed = await showCurrencyDeleteConfirm(context, currency);
    if (confirmed != true || !mounted) return;
    setState(() {
      _currencies.removeWhere((item) => _selected.contains(item.code));
      _selected.clear();
    });
    showCurrencyToast(context, '已删除所选货币');
  }

  void _handleAction(Currency currency, String action) {
    switch (action) {
      case '编辑':
        _editCurrency(currency);
      case '启用':
        setState(() {
          _currencies = [
            for (final item in _currencies)
              item.code == currency.code ? item.copyWith(enabled: true) : item,
          ];
        });
        showCurrencyToast(context, '已启用 ${currency.zhName}');
      case '停用':
        setState(() {
          _currencies = [
            for (final item in _currencies)
              item.code == currency.code ? item.copyWith(enabled: false) : item,
          ];
        });
        showCurrencyToast(context, '已停用 ${currency.zhName}');
      case '删除':
        _deleteCurrency(currency);
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _visibleCurrencies;
    final allSelected =
        rows.isNotEmpty &&
        rows.every((currency) => _selected.contains(currency.code));
    return Padding(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CurrencyFilterBar(
            status: _status,
            onNameQueryChanged: (value) => setState(() => _nameQuery = value),
            onCodeQueryChanged: (value) => setState(() => _codeQuery = value),
            onSymbolQueryChanged: (value) =>
                setState(() => _symbolQuery = value),
            onStatusChanged: (value) => setState(() {
              _status = value;
              _selected.clear();
            }),
            onAdd: _addCurrency,
          ),
          const SizedBox(height: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.sm,
            runSpacing: RuQiSpacing.xs,
            children: [
              OutlinedButton(
                onPressed: () => _setSelectedEnabled(true),
                child: const Text('启用'),
              ),
              OutlinedButton(
                onPressed: () => _setSelectedEnabled(false),
                child: const Text('停用'),
              ),
              OutlinedButton(onPressed: _editSelected, child: const Text('编辑')),
              OutlinedButton(
                onPressed: _deleteSelected,
                child: const Text('删除'),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          Expanded(
            child: _CurrencyTable(
              rows: rows,
              selected: _selected,
              allSelected: allSelected,
              onToggleAll: () => _toggleAll(rows),
              onToggle: _toggle,
              onAction: _handleAction,
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrencyFilterBar extends StatelessWidget {
  const _CurrencyFilterBar({
    required this.status,
    required this.onNameQueryChanged,
    required this.onCodeQueryChanged,
    required this.onSymbolQueryChanged,
    required this.onStatusChanged,
    required this.onAdd,
  });

  final String status;
  final ValueChanged<String> onNameQueryChanged;
  final ValueChanged<String> onCodeQueryChanged;
  final ValueChanged<String> onSymbolQueryChanged;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: RuQiSearchField(
            labelText: '货币名称',
            hintText: '请输入货币名称',
            onChanged: onNameQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.md),
        Expanded(
          flex: 2,
          child: RuQiSearchField(
            labelText: '货币代码',
            hintText: '输入货币代码',
            onChanged: onCodeQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.md),
        Expanded(
          flex: 2,
          child: RuQiSearchField(
            labelText: '符号',
            hintText: '输入货币符号',
            onChanged: onSymbolQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.xl),
        _StatusOption(
          label: '启用中',
          selected: status == '启用中',
          onTap: () => onStatusChanged('启用中'),
        ),
        const SizedBox(width: RuQiSpacing.lg),
        _StatusOption(
          label: '已停用',
          selected: status == '已停用',
          onTap: () => onStatusChanged('已停用'),
        ),
        const Spacer(),
        FilledButton(
          onPressed: onAdd,
          style: RuQiButtonStyles.primary(context),
          child: const Text('添加'),
        ),
      ],
    );
  }
}

class _StatusOption extends StatelessWidget {
  const _StatusOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 18,
              color: selected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
            const SizedBox(width: RuQiSpacing.xs),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _CurrencyTable extends StatelessWidget {
  const _CurrencyTable({
    required this.rows,
    required this.selected,
    required this.allSelected,
    required this.onToggleAll,
    required this.onToggle,
    required this.onAction,
  });

  final List<Currency> rows;
  final Set<String> selected;
  final bool allSelected;
  final VoidCallback onToggleAll;
  final ValueChanged<String> onToggle;
  final void Function(Currency, String) onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth > _currencyTableMinWidth
              ? constraints.maxWidth
              : _currencyTableMinWidth;
          return SingleChildScrollView(
            key: const ValueKey('currency-table-horizontal-scroll'),
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  _CurrencyHeader(
                    allSelected: allSelected,
                    onToggleAll: onToggleAll,
                  ),
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                  Expanded(
                    child: rows.isEmpty
                        ? const Center(child: Text('无匹配货币'))
                        : ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: rows.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              color: theme.colorScheme.outlineVariant,
                            ),
                            itemBuilder: (context, index) {
                              final currency = rows[index];
                              return _CurrencyRow(
                                currency: currency,
                                selected: selected.contains(currency.code),
                                onToggle: () => onToggle(currency.code),
                                onAction: (action) =>
                                    onAction(currency, action),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CurrencyHeader extends StatelessWidget {
  const _CurrencyHeader({required this.allSelected, required this.onToggleAll});

  final bool allSelected;
  final VoidCallback onToggleAll;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
      color: theme.colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          SizedBox(
            width: _currencyCheckboxWidth,
            child: Checkbox(
              value: allSelected,
              onChanged: (_) => onToggleAll(),
              visualDensity: VisualDensity.compact,
            ),
          ),
          SizedBox(
            width: _currencyNameWidth,
            child: Text('货币名称', style: style),
          ),
          SizedBox(
            width: _currencyCodeWidth,
            child: Text('货币代码', style: style),
          ),
          SizedBox(
            width: _currencySymbolWidth,
            child: Text('符号', style: style),
          ),
          SizedBox(
            width: _currencyDecimalsWidth,
            child: Text('小数位', style: style),
          ),
          SizedBox(
            width: _currencyFloatWidth,
            child: Text('汇率浮动', style: style),
          ),
          SizedBox(
            width: _currencySiteRateWidth,
            child: Text('网站汇率', style: style),
          ),
          SizedBox(
            width: _currencyLiveRateWidth,
            child: Text('实时汇率', style: style),
          ),
          SizedBox(
            width: _currencyBaseWidth,
            child: Text('基础货币', style: style),
          ),
          SizedBox(
            width: _currencyStatusWidth,
            child: Text('状态', style: style),
          ),
          SizedBox(
            width: _currencyActionsWidth,
            child: Text('操作', style: style),
          ),
        ],
      ),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow({
    required this.currency,
    required this.selected,
    required this.onToggle,
    required this.onAction,
  });

  final Currency currency;
  final bool selected;
  final VoidCallback onToggle;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
          : Colors.transparent,
      child: Container(
        height: 58,
        padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
        child: Row(
          children: [
            SizedBox(
              width: _currencyCheckboxWidth,
              child: Checkbox(
                value: selected,
                onChanged: (_) => onToggle(),
                visualDensity: VisualDensity.compact,
              ),
            ),
            _CurrencyCell(
              width: _currencyNameWidth,
              primary: '${currency.zhName} / ${currency.enName}',
            ),
            _CurrencyCell(width: _currencyCodeWidth, primary: currency.code),
            _CurrencyCell(
              width: _currencySymbolWidth,
              primary: currency.symbol,
            ),
            _CurrencyCell(
              width: _currencyDecimalsWidth,
              primary: '${currency.decimals}',
            ),
            _CurrencyCell(
              width: _currencyFloatWidth,
              primary: currency.rateFloat,
            ),
            _CurrencyCell(
              width: _currencySiteRateWidth,
              primary: currency.siteRate,
            ),
            _CurrencyCell(
              width: _currencyLiveRateWidth,
              primary: currency.liveRate,
            ),
            SizedBox(
              width: _currencyBaseWidth,
              child: Text(
                currency.isBase ? '是' : '无',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: currency.isBase
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: currency.isBase
                      ? FontWeight.w600
                      : FontWeight.w400,
                ),
              ),
            ),
            SizedBox(
              width: _currencyStatusWidth,
              child: Text(
                currency.enabled ? '启用中' : '已停用',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: currency.enabled
                      ? theme.colorScheme.primary
                      : theme.colorScheme.error,
                ),
              ),
            ),
            SizedBox(
              width: _currencyActionsWidth,
              child: RuQiRowActionsMenu(
                actions: [
                  RuQiRowAction('编辑', () => onAction('编辑')),
                  RuQiRowAction('启用', () => onAction('启用')),
                  RuQiRowAction('停用', () => onAction('停用')),
                  RuQiRowAction('删除', () => onAction('删除')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CurrencyCell extends StatelessWidget {
  const _CurrencyCell({required this.width, required this.primary});

  final double width;
  final String primary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        primary,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
