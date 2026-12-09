import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'region_country_models.dart';

/// 打开地区新增 / 编辑弹窗。
Future<RegionCountry?> showRegionCountryEditPanel(
  BuildContext context, {
  RegionCountry? region,
}) {
  return showDialog<RegionCountry>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.48),
    builder: (_) => _RegionCountryEditDialog(region: region),
  );
}

class _RegionCountryEditDialog extends StatefulWidget {
  const _RegionCountryEditDialog({this.region});

  final RegionCountry? region;

  @override
  State<_RegionCountryEditDialog> createState() =>
      _RegionCountryEditDialogState();
}

class _RegionCountryEditDialogState extends State<_RegionCountryEditDialog> {
  late final TextEditingController _zhName;
  late final TextEditingController _localName;
  late final TextEditingController _localCode;
  late final TextEditingController _code2;
  late final TextEditingController _code3;
  late final TextEditingController _codeNum;
  late final TextEditingController _dialCode;
  late final TextEditingController _phoneArea;
  late final TextEditingController _postalCode;
  late final TextEditingController _domain;
  late String _continent;

  static const _continents = ['AS1', 'AS2', 'AS3', 'AS4', 'AS5'];

  @override
  void initState() {
    super.initState();
    final region = widget.region;
    _zhName = TextEditingController(text: region?.zhName ?? '');
    _localName = TextEditingController(
      text: region == null || region.localName == '--' ? '' : region.localName,
    );
    _localCode = TextEditingController(
      text: region?.localCode == '--' ? '' : region?.localCode ?? '',
    );
    _code2 = TextEditingController(text: region?.code2 ?? '');
    _code3 = TextEditingController(text: region?.code3 ?? '');
    _codeNum = TextEditingController(text: region?.codeNum ?? '');
    _dialCode = TextEditingController(text: region?.dialCode ?? '');
    _phoneArea = TextEditingController(
      text: region?.phoneArea == '--' ? '' : region?.phoneArea ?? '',
    );
    _postalCode = TextEditingController(
      text: region?.postalCode == '--' ? '' : region?.postalCode ?? '',
    );
    _domain = TextEditingController(
      text: region?.domain == '--' ? '' : region?.domain ?? '',
    );
    _continent = region?.continent ?? 'AS1';
  }

  @override
  void dispose() {
    _zhName.dispose();
    _localName.dispose();
    _localCode.dispose();
    _code2.dispose();
    _code3.dispose();
    _codeNum.dispose();
    _dialCode.dispose();
    _phoneArea.dispose();
    _postalCode.dispose();
    _domain.dispose();
    super.dispose();
  }

  void _save() {
    final current = widget.region;
    final name = _zhName.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      (current ??
              const RegionCountry(
                zhName: '',
                code2: '',
                code3: '',
                codeNum: '',
                dialCode: '',
                continent: 'AS1',
              ))
          .copyWith(
            zhName: name,
            localName: _localName.text.trim().isEmpty
                ? name
                : _localName.text.trim(),
            localCode: _localCode.text.trim().isEmpty
                ? '--'
                : _localCode.text.trim(),
            code2: _code2.text.trim().toUpperCase(),
            code3: _code3.text.trim().toUpperCase(),
            codeNum: _codeNum.text.trim(),
            dialCode: _dialCode.text.trim(),
            phoneArea: _phoneArea.text.trim().isEmpty
                ? '--'
                : _phoneArea.text.trim(),
            postalCode: _postalCode.text.trim().isEmpty
                ? '--'
                : _postalCode.text.trim(),
            domain: _domain.text.trim().isEmpty ? '--' : _domain.text.trim(),
            continent: _continent,
            lastEditor: 'account001',
            updatedAt: '3/29/2022 10:04:32',
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.region != null;
    return Dialog(
      insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 840),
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
                padding: const EdgeInsets.fromLTRB(
                  RuQiSpacing.xl,
                  RuQiSpacing.lg,
                  RuQiSpacing.xl,
                  RuQiSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Field(
                      controller: _zhName,
                      label: '* 地区&国家名称',
                      hint: '地区&国家名称',
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _localName,
                      label: '* 本地语言：地区&国家名称',
                      hint: '本地语言：地区&国家名称',
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _localCode,
                      label: '地区&国家简称(i18n)',
                      hint: '如 zh-CN',
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: _Field(
                            controller: _code2,
                            label: '* 两字母代码',
                            hint: '如 CN',
                          ),
                        ),
                        const SizedBox(width: RuQiSpacing.md),
                        Expanded(
                          child: _Field(
                            controller: _code3,
                            label: '* 三字母代码',
                            hint: '如 CHN',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _codeNum,
                      label: '* 数字代码',
                      hint: '如 156',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _dialCode,
                      label: '* 国际冠码',
                      hint: '如 86',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _phoneArea,
                      label: '* 国际电话区号',
                      hint: '如 00',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _postalCode,
                      label: '* 国际邮编',
                      hint: '如 999001',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _Field(
                      controller: _domain,
                      label: '* 国际域名缩写',
                      hint: '如 .cn',
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: _continent,
                      decoration: const InputDecoration(labelText: '* 大洲代码'),
                      items: [
                        for (final continent in _continents)
                          DropdownMenuItem(
                            value: continent,
                            child: Text(continent),
                          ),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _continent = value);
                      },
                    ),
                    if (editing) ...[
                      const SizedBox(height: RuQiSpacing.lg),
                      _AuditLine(
                        label: '最后编辑',
                        user: widget.region!.lastEditor,
                        time: widget.region!.updatedAt,
                      ),
                      const SizedBox(height: RuQiSpacing.xs),
                      _AuditLine(
                        label: '创建',
                        user: widget.region!.creator,
                        time: widget.region!.createdAt,
                      ),
                    ],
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
                    child: const Text('保存'),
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

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(labelText: label, hintText: hint),
    );
  }
}

class _AuditLine extends StatelessWidget {
  const _AuditLine({
    required this.label,
    required this.user,
    required this.time,
  });

  final String label;
  final String user;
  final String time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SizedBox(
          width: 120,
          child: Text(user, style: theme.textTheme.bodySmall),
        ),
        Text(time, style: theme.textTheme.bodySmall),
      ],
    );
  }
}
