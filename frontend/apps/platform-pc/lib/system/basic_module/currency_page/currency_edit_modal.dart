import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'currency_models.dart';

/// 打开货币新增 / 编辑弹窗。
Future<Currency?> showCurrencyEditPanel(
  BuildContext context, {
  Currency? currency,
}) {
  return showDialog<Currency>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.48),
    builder: (_) => _CurrencyEditDialog(currency: currency),
  );
}

class _CurrencyEditDialog extends StatefulWidget {
  const _CurrencyEditDialog({this.currency});

  final Currency? currency;

  @override
  State<_CurrencyEditDialog> createState() => _CurrencyEditDialogState();
}

class _CurrencyEditDialogState extends State<_CurrencyEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _code;
  late final TextEditingController _symbol;
  late final TextEditingController _decimals;
  late final TextEditingController _rate;
  late final TextEditingController _rateFloat;
  late String _rateMode;
  late bool _isBase;

  @override
  void initState() {
    super.initState();
    final currency = widget.currency;
    _name = TextEditingController(text: currency?.zhName ?? '');
    _code = TextEditingController(text: currency?.code ?? '');
    _symbol = TextEditingController(text: currency?.symbol ?? '');
    _decimals = TextEditingController(text: '${currency?.decimals ?? 2}');
    _rate = TextEditingController(
      text: currency?.quoteRate.isNotEmpty == true
          ? currency!.quoteRate
          : currency?.siteRate ?? '',
    );
    _rateFloat = TextEditingController(text: currency?.rateFloat ?? '');
    _rateMode = currency?.rateMode ?? '固定汇率';
    _isBase = currency?.isBase ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _symbol.dispose();
    _decimals.dispose();
    _rate.dispose();
    _rateFloat.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    final code = _code.text.trim().toUpperCase();
    if (name.isEmpty || code.isEmpty) return;
    final current = widget.currency;
    final rate = _rate.text.trim();
    Navigator.of(context).pop(
      (current ??
              const Currency(
                code: '',
                symbol: '',
                zhName: '',
                enName: '',
                decimals: 2,
                rateFloat: '',
                siteRate: '',
                liveRate: '',
              ))
          .copyWith(
            zhName: name,
            code: code,
            symbol: _symbol.text.trim(),
            decimals: int.tryParse(_decimals.text) ?? 2,
            rateMode: _rateMode,
            quoteRate: rate,
            siteRate: rate.isEmpty ? current?.siteRate ?? '--' : rate,
            rateFloat: _rateFloat.text.trim(),
            isBase: _isBase,
            liveRate: _rateMode == '实时汇率'
                ? '$rate(${current?.liveProvider ?? 'Xe'})'
                : current?.liveRate ?? '--',
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.currency != null;
    return Dialog(
      insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 800),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RuQiSpacing.xl,
                RuQiSpacing.lg,
                RuQiSpacing.md,
                RuQiSpacing.sm,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      editing ? '编辑' : '添加',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: '关闭',
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(RuQiSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: '名称',
                        hintText: '名字',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    TextField(
                      controller: _code,
                      decoration: const InputDecoration(
                        labelText: '代码',
                        hintText: '货币代码',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    TextField(
                      controller: _symbol,
                      decoration: const InputDecoration(
                        labelText: '符号',
                        hintText: '货币符号',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    TextField(
                      controller: _decimals,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '小数位',
                        hintText: '货币小数位数',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    Text(
                      '汇率',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.xs),
                    _RateModeOptions(
                      value: _rateMode,
                      onChanged: (value) => setState(() => _rateMode = value),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    if (_rateMode == '固定汇率')
                      Row(
                        children: [
                          Text(
                            '1 ${_isBase ? widget.currency?.code ?? 'BASE' : 'USD'} =',
                            style: theme.textTheme.bodySmall,
                          ),
                          const SizedBox(width: RuQiSpacing.xs),
                          Expanded(
                            child: TextField(
                              controller: _rate,
                              decoration: const InputDecoration(
                                hintText: '请输入',
                              ),
                            ),
                          ),
                        ],
                      )
                    else ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: RuQiSpacing.sm,
                          vertical: RuQiSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '1 ${_code.text.isEmpty ? 'BASE' : _code.text} = '
                          '${_rate.text.isEmpty ? '--' : _rate.text} '
                          '${_isBase ? _code.text : 'USD'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(height: RuQiSpacing.sm),
                      TextField(
                        controller: _rate,
                        decoration: InputDecoration(
                          labelText:
                              '来自 ${widget.currency?.liveProvider ?? 'Xe'}',
                          hintText: '请输入',
                        ),
                      ),
                    ],
                    const SizedBox(height: RuQiSpacing.md),
                    TextField(
                      controller: _rateFloat,
                      decoration: const InputDecoration(
                        labelText: '固定上浮',
                        hintText: '请输入',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    SwitchListTile(
                      value: _isBase,
                      onChanged: (value) => setState(() => _isBase = value),
                      title: const Text('设为基础货币'),
                      subtitle: const Text('基础货币作为全站汇率的换算锚点。'),
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (editing)
                      Text(
                        '网站汇率：1 ${widget.currency!.code} = '
                        '${widget.currency!.siteRate} CNY',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.all(RuQiSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  FilledButton(
                    style: RuQiButtonStyles.primary(context),
                    onPressed: _save,
                    child: Text(editing ? '保存' : '创建'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RateModeOptions extends StatelessWidget {
  const _RateModeOptions({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final mode in const ['固定汇率', '实时汇率'])
          Padding(
            padding: const EdgeInsets.only(right: RuQiSpacing.lg),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => onChanged(mode),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      value == mode
                          ? Icons.radio_button_checked_rounded
                          : Icons.radio_button_off_rounded,
                      size: 18,
                      color: value == mode
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    Text(mode),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
