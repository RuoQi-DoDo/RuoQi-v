import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'region_country_models.dart';

Future<void> showRegionAdminDialog(BuildContext context, RegionCountry region) {
  return showDialog<void>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.46),
    builder: (_) => _RegionAdminDialog(region: region),
  );
}

class _AdminRegion {
  const _AdminRegion({
    required this.zhName,
    required this.localName,
    required this.code,
    required this.postalCode,
    required this.phoneArea,
    required this.enabled,
  });

  final String zhName;
  final String localName;
  final String code;
  final String postalCode;
  final String phoneArea;
  final bool enabled;

  _AdminRegion copyWith({
    String? zhName,
    String? localName,
    String? code,
    String? postalCode,
    String? phoneArea,
    bool? enabled,
  }) {
    return _AdminRegion(
      zhName: zhName ?? this.zhName,
      localName: localName ?? this.localName,
      code: code ?? this.code,
      postalCode: postalCode ?? this.postalCode,
      phoneArea: phoneArea ?? this.phoneArea,
      enabled: enabled ?? this.enabled,
    );
  }
}

class _RegionAdminDialog extends StatefulWidget {
  const _RegionAdminDialog({required this.region});

  final RegionCountry region;

  @override
  State<_RegionAdminDialog> createState() => _RegionAdminDialogState();
}

class _RegionAdminDialogState extends State<_RegionAdminDialog> {
  late final List<_AdminRegion> _regions;
  final Set<String> _selected = {};
  String _nameQuery = '';
  String _codeQuery = '';

  List<_AdminRegion> get _visibleRegions {
    final name = _nameQuery.trim().toLowerCase();
    final code = _codeQuery.trim().toLowerCase();
    return [
      for (final region in _regions)
        if ((name.isEmpty ||
                region.zhName.toLowerCase().contains(name) ||
                region.localName.toLowerCase().contains(name)) &&
            (code.isEmpty || region.code.toLowerCase().contains(code)))
          region,
    ];
  }

  @override
  void initState() {
    super.initState();
    final country = widget.region.zhName;
    _regions = [
      _AdminRegion(
        zhName: country == '中国' ? '广东省' : '$country 省级区域',
        localName: country == '中国' ? 'Guangdong Province' : country,
        code: '${widget.region.codeNum}40000',
        postalCode: '--',
        phoneArea: '--',
        enabled: true,
      ),
      _AdminRegion(
        zhName: country == '中国' ? '广州市' : '$country 城市',
        localName: country == '中国' ? 'Guangzhou' : country,
        code: '${widget.region.codeNum}40100',
        postalCode: '510000',
        phoneArea: '020',
        enabled: false,
      ),
      _AdminRegion(
        zhName: country == '中国' ? '深圳市' : '$country 城市二',
        localName: country == '中国' ? 'Shenzhen' : country,
        code: '${widget.region.codeNum}40300',
        postalCode: '518000',
        phoneArea: '0755',
        enabled: true,
      ),
      _AdminRegion(
        zhName: country == '中国' ? '福田区' : '$country 区县',
        localName: country == '中国' ? 'Futian district' : country,
        code: '${widget.region.codeNum}40303',
        postalCode: '518000',
        phoneArea: '0755',
        enabled: true,
      ),
    ];
  }

  Future<void> _edit([_AdminRegion? region]) async {
    final result = await showDialog<_AdminRegion>(
      context: context,
      builder: (_) => _AdminRegionEditDialog(
        countryName: widget.region.zhName,
        region: region,
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (region == null) {
        _regions.add(result);
      } else {
        final index = _regions.indexOf(region);
        if (index >= 0) _regions[index] = result;
      }
    });
  }

  void _toggle(String code) {
    setState(() {
      if (!_selected.remove(code)) _selected.add(code);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = _visibleRegions;
    return Dialog(
      insetPadding: const EdgeInsets.all(RuQiSpacing.lg),
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180, maxHeight: 760),
        child: Padding(
          padding: const EdgeInsets.all(RuQiSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: '返回',
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Text(
                    '您当前所在位置：国家&地区 > 行政区域',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: '关闭',
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Row(
                children: [
                  SizedBox(
                    width: 260,
                    child: RuQiSearchField(
                      labelText: '地区&国际名称',
                      hintText: '请输入名称',
                      onChanged: (value) => setState(() => _nameQuery = value),
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.md),
                  SizedBox(
                    width: 260,
                    child: RuQiSearchField(
                      labelText: '区域代码',
                      hintText: '请输入区域代码',
                      onChanged: (value) => setState(() => _codeQuery = value),
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.lg),
                  const Text('启用中'),
                  const SizedBox(width: RuQiSpacing.lg),
                  const Text('已停用'),
                  const Spacer(),
                  FilledButton(
                    onPressed: _edit,
                    style: RuQiButtonStyles.primary(context),
                    child: const Text('添加'),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              Wrap(
                spacing: RuQiSpacing.sm,
                children: [
                  for (final action in const ['启用', '停用', '编辑', '删除'])
                    OutlinedButton(onPressed: () {}, child: Text(action)),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              Expanded(
                child: Container(
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 46,
                        padding: const EdgeInsets.symmetric(
                          horizontal: RuQiSpacing.md,
                        ),
                        color: theme.colorScheme.surfaceContainerLow,
                        child: const Row(
                          children: [
                            SizedBox(width: 44),
                            Expanded(flex: 22, child: Text('行政区域简称(i18n)')),
                            Expanded(flex: 18, child: Text('本地语简称')),
                            Expanded(flex: 12, child: Text('区域代码')),
                            Expanded(flex: 10, child: Text('邮编')),
                            Expanded(flex: 10, child: Text('电话区号')),
                            SizedBox(width: 80, child: Text('坐标文件')),
                            SizedBox(width: 60, child: Text('操作')),
                          ],
                        ),
                      ),
                      Divider(
                        height: 1,
                        color: theme.colorScheme.outlineVariant,
                      ),
                      Expanded(
                        child: ListView.separated(
                          itemCount: rows.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: theme.colorScheme.outlineVariant,
                          ),
                          itemBuilder: (context, index) {
                            final region = rows[index];
                            return Container(
                              height: 62,
                              padding: const EdgeInsets.symmetric(
                                horizontal: RuQiSpacing.md,
                              ),
                              color: _selected.contains(region.code)
                                  ? theme.colorScheme.primaryContainer
                                        .withValues(alpha: 0.35)
                                  : null,
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 44,
                                    child: Checkbox(
                                      value: _selected.contains(region.code),
                                      onChanged: (_) => _toggle(region.code),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 22,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(region.zhName),
                                        Text(
                                          region.enabled ? '已启用' : '已停用',
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                color: region.enabled
                                                    ? theme.colorScheme.primary
                                                    : theme.colorScheme.error,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Expanded(
                                    flex: 18,
                                    child: Text(region.localName),
                                  ),
                                  Expanded(flex: 12, child: Text(region.code)),
                                  Expanded(
                                    flex: 10,
                                    child: Text(region.postalCode),
                                  ),
                                  Expanded(
                                    flex: 10,
                                    child: Text(region.phoneArea),
                                  ),
                                  const SizedBox(
                                    width: 80,
                                    child: TextButton(
                                      onPressed: null,
                                      child: Text('上传文件'),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 60,
                                    child: RuQiRowActionsMenu(
                                      actions: [
                                        RuQiRowAction('新增下级', () => _edit()),
                                        RuQiRowAction(
                                          '编辑',
                                          () => _edit(region),
                                        ),
                                        RuQiRowAction('多语言', () {}),
                                        RuQiRowAction('删除', () {
                                          setState(
                                            () => _regions.remove(region),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdminRegionEditDialog extends StatefulWidget {
  const _AdminRegionEditDialog({required this.countryName, this.region});

  final String countryName;
  final _AdminRegion? region;

  @override
  State<_AdminRegionEditDialog> createState() => _AdminRegionEditDialogState();
}

class _AdminRegionEditDialogState extends State<_AdminRegionEditDialog> {
  late final TextEditingController _name;
  late final TextEditingController _localName;
  late final TextEditingController _code;
  late final TextEditingController _postalCode;
  late final TextEditingController _phoneArea;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.region?.zhName ?? '');
    _localName = TextEditingController(text: widget.region?.localName ?? '');
    _code = TextEditingController(text: widget.region?.code ?? '');
    _postalCode = TextEditingController(text: widget.region?.postalCode ?? '');
    _phoneArea = TextEditingController(text: widget.region?.phoneArea ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _localName.dispose();
    _code.dispose();
    _postalCode.dispose();
    _phoneArea.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(
      _AdminRegion(
        zhName: name,
        localName: _localName.text.trim().isEmpty
            ? name
            : _localName.text.trim(),
        code: _code.text.trim(),
        postalCode: _postalCode.text.trim().isEmpty
            ? '--'
            : _postalCode.text.trim(),
        phoneArea: _phoneArea.text.trim().isEmpty
            ? '--'
            : _phoneArea.text.trim(),
        enabled: widget.region?.enabled ?? true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(RuQiSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.region == null ? '添加' : '编辑',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: RuQiSpacing.lg),
              RuQiSelectField<String>(
                value: widget.countryName,
                label: '上级区域',
                isRequired: true,
                options: [
                  RuQiSelectOption(
                    value: widget.countryName,
                    label: widget.countryName,
                  ),
                ],
                onChanged: (_) {},
              ),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(
                controller: _name,
                label: '区域名称',
                isRequired: true,
                hintText: '简体中文：区域名称',
              ),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(controller: _localName, label: '本地语简称'),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(controller: _code, label: '区域代码', isRequired: true),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(controller: _postalCode, label: '邮编'),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(controller: _phoneArea, label: '电话区号'),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(
                readOnly: true,
                label: '坐标文件',
                hintText: '坐标 json 文件',
              ),
              const SizedBox(height: RuQiSpacing.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  FilledButton(onPressed: _save, child: const Text('保存')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
