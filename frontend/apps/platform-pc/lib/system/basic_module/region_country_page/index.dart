import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../import_regions_page/index.dart';
import 'region_admin_dialog.dart';
import 'region_country_edit_modal.dart';
import 'region_country_models.dart';
import 'region_country_toast.dart';
import 'region_delete_confirm_dialog.dart';
import 'region_status_dialogs.dart';

const _regionNameWidth = 220.0;
const _regionLocalCodeWidth = 118.0;
const _regionLocalNameWidth = 180.0;
const _regionShortCodeWidth = 88.0;
const _regionNumberCodeWidth = 92.0;
const _regionDialCodeWidth = 96.0;
const _regionPhoneAreaWidth = 96.0;
const _regionPostalWidth = 96.0;
const _regionDomainWidth = 96.0;
const _regionContinentWidth = 88.0;
const _regionCoordinatesWidth = 100.0;
const _regionActionsWidth = 72.0;
const _regionCheckboxWidth = 42.0;
const _regionTableMinWidth =
    _regionCheckboxWidth +
    _regionNameWidth +
    _regionLocalCodeWidth +
    _regionLocalNameWidth +
    _regionShortCodeWidth * 2 +
    _regionNumberCodeWidth +
    _regionDialCodeWidth +
    _regionPhoneAreaWidth +
    _regionPostalWidth +
    _regionDomainWidth +
    _regionContinentWidth +
    _regionCoordinatesWidth +
    _regionActionsWidth +
    56;

/// 基础-地区&国家：筛选、批量操作与完整国家/地区资料表。
class RegionCountryBody extends StatefulWidget {
  const RegionCountryBody({super.key});

  @override
  State<RegionCountryBody> createState() => _RegionCountryBodyState();
}

class _RegionCountryBodyState extends State<RegionCountryBody> {
  late List<RegionCountry> _regions;
  final Set<String> _selected = {};
  String _nameQuery = '';
  String _codeQuery = '';
  String _domainQuery = '';
  String _status = '启用中';
  bool _showImport = false;

  @override
  void initState() {
    super.initState();
    _regions = [...regionCountries];
  }

  List<RegionCountry> get _visibleRegions {
    return [
      for (final region in _regions)
        if (_matchesStatus(region) &&
            _matchesText([region.zhName, region.localName], _nameQuery) &&
            _matchesText([
              region.code2,
              region.code3,
              region.codeNum,
              region.dialCode,
            ], _codeQuery) &&
            _matchesText([region.domain], _domainQuery))
          region,
    ];
  }

  bool _matchesStatus(RegionCountry region) {
    return _status == '启用中' ? region.enabled : !region.enabled;
  }

  bool _matchesText(List<String> values, String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return values.any((value) => value.toLowerCase().contains(normalized));
  }

  void _toggleRow(String code) {
    setState(() {
      if (!_selected.remove(code)) {
        _selected.add(code);
      }
    });
  }

  void _toggleAll(List<RegionCountry> rows) {
    setState(() {
      final codes = rows.map((row) => row.code2).toSet();
      if (codes.isNotEmpty && codes.every(_selected.contains)) {
        _selected.removeAll(codes);
      } else {
        _selected.addAll(codes);
      }
    });
  }

  Future<void> _setEnabled(bool enabled) async {
    if (_selected.isEmpty) {
      showRegionCountryToast(context, '请先选择地区');
      return;
    }
    final selectedRegions = [
      for (final region in _regions)
        if (_selected.contains(region.code2)) region,
    ];
    final first = selectedRegions.first;
    final confirmed = enabled
        ? await showRegionEnableConfirm(context, first)
        : await showRegionDisableConfirm(context, first);
    if (confirmed != true || !mounted) return;
    if (enabled) {
      final passed = await showRegionActivationFlow(context, first);
      if (!passed || !mounted) return;
    }
    setState(() {
      _regions = [
        for (final region in _regions)
          _selected.contains(region.code2)
              ? region.copyWith(enabled: enabled)
              : region,
      ];
    });
    showRegionCountryToast(
      context,
      enabled
          ? '已启用 ${selectedRegions.length} 个地区'
          : '已停用 ${selectedRegions.length} 个地区',
    );
  }

  Future<void> _addRegion() async {
    final created = await showRegionCountryEditPanel(context);
    if (created == null || !mounted) return;
    setState(() => _regions.add(created));
    showRegionCountryToast(context, '地区已添加');
  }

  Future<void> _editSelected() async {
    final selected = _regions.where(
      (region) => _selected.contains(region.code2),
    );
    if (selected.length != 1) {
      showRegionCountryToast(context, '请选择一条地区记录进行编辑');
      return;
    }
    await _editRegion(selected.first);
  }

  Future<void> _editRegion(RegionCountry region) async {
    final updated = await showRegionCountryEditPanel(context, region: region);
    if (updated == null || !mounted) return;
    setState(() {
      final index = _regions.indexWhere((item) => item.code2 == region.code2);
      if (index >= 0) _regions[index] = updated;
    });
    showRegionCountryToast(context, '地区资料已保存');
  }

  Future<void> _deleteSelected() async {
    if (_selected.isEmpty) {
      showRegionCountryToast(context, '请先选择地区');
      return;
    }
    final region = _regions.firstWhere(
      (item) => _selected.contains(item.code2),
    );
    final confirmed = await showRegionDeleteConfirm(context, region);
    if (confirmed != true || !mounted) return;
    setState(() {
      _regions.removeWhere((item) => _selected.contains(item.code2));
      _selected.clear();
    });
    showRegionCountryToast(context, '地区已删除');
  }

  Future<void> _deleteRegion(RegionCountry region) async {
    final confirmed = await showRegionDeleteConfirm(context, region);
    if (confirmed != true || !mounted) return;
    setState(() {
      _regions.removeWhere((item) => item.code2 == region.code2);
      _selected.remove(region.code2);
    });
    showRegionCountryToast(context, '已删除 ${region.zhName}');
  }

  void _handleRowAction(RegionCountry region, String action) {
    switch (action) {
      case '编辑':
        _editRegion(region);
      case '行政区域':
        showRegionAdminDialog(context, region);
      case '多语言':
        showRegionCountryToast(context, '正在管理 ${region.zhName} 的多语言资料');
      case '删除':
        _deleteRegion(region);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showImport) {
      final theme = Theme.of(context);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => _showImport = false),
                  tooltip: '返回地区&国家',
                  icon: const Icon(Icons.arrow_back_rounded, size: 20),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  '您当前所在位置：地区&国家 > 导入地区',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Expanded(child: ImportRegionsBody(embedded: true)),
        ],
      );
    }
    final rows = _visibleRegions;
    final allSelected =
        rows.isNotEmpty &&
        rows.every((region) => _selected.contains(region.code2));

    return Padding(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _RegionFilterBar(
            status: _status,
            onNameQueryChanged: (value) => setState(() => _nameQuery = value),
            onCodeQueryChanged: (value) => setState(() => _codeQuery = value),
            onDomainQueryChanged: (value) =>
                setState(() => _domainQuery = value),
            onStatusChanged: (value) => setState(() {
              _status = value;
              _selected.clear();
            }),
            onImport: () => setState(() => _showImport = true),
            onAdd: _addRegion,
          ),
          const SizedBox(height: RuQiSpacing.md),
          _BulkActionBar(
            onEnable: () => _setEnabled(true),
            onDisable: () => _setEnabled(false),
            onEdit: _editSelected,
            onDelete: _deleteSelected,
          ),
          const SizedBox(height: RuQiSpacing.md),
          Expanded(
            child: _RegionTable(
              rows: rows,
              selected: _selected,
              allSelected: allSelected,
              onToggleAll: () => _toggleAll(rows),
              onToggleRow: _toggleRow,
              onRowAction: _handleRowAction,
              onUpload: (region) {
                showRegionCountryToast(context, '正在上传 ${region.zhName} 的坐标文件');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RegionFilterBar extends StatelessWidget {
  const _RegionFilterBar({
    required this.status,
    required this.onNameQueryChanged,
    required this.onCodeQueryChanged,
    required this.onDomainQueryChanged,
    required this.onStatusChanged,
    required this.onImport,
    required this.onAdd,
  });

  final String status;
  final ValueChanged<String> onNameQueryChanged;
  final ValueChanged<String> onCodeQueryChanged;
  final ValueChanged<String> onDomainQueryChanged;
  final ValueChanged<String> onStatusChanged;
  final VoidCallback onImport;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 3,
          child: RuQiSearchField(
            labelText: '地区&国际名称',
            hintText: '请输入名称',
            onChanged: onNameQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.md),
        Expanded(
          flex: 2,
          child: RuQiSearchField(
            labelText: '字母/数字代码',
            hintText: '输入地区代码',
            onChanged: onCodeQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.md),
        Expanded(
          flex: 2,
          child: RuQiSearchField(
            labelText: '国际域名',
            hintText: '输入域名',
            onChanged: onDomainQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.xl),
        _StatusRadio(
          label: '启用中',
          selected: status == '启用中',
          onTap: () => onStatusChanged('启用中'),
        ),
        const SizedBox(width: RuQiSpacing.lg),
        _StatusRadio(
          label: '已停用',
          selected: status == '已停用',
          onTap: () => onStatusChanged('已停用'),
        ),
        const Spacer(),
        OutlinedButton.icon(
          onPressed: onImport,
          icon: const Icon(Icons.upload_file_outlined, size: 17),
          label: const Text('导入地区'),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        FilledButton(
          onPressed: onAdd,
          style: RuQiButtonStyles.primary(context),
          child: const Text('添加'),
        ),
      ],
    );
  }
}

class _StatusRadio extends StatelessWidget {
  const _StatusRadio({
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

class _BulkActionBar extends StatelessWidget {
  const _BulkActionBar({
    required this.onEnable,
    required this.onDisable,
    required this.onEdit,
    required this.onDelete,
  });

  final VoidCallback onEnable;
  final VoidCallback onDisable;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: RuQiSpacing.sm,
      runSpacing: RuQiSpacing.xs,
      children: [
        OutlinedButton(onPressed: onEnable, child: const Text('启用')),
        OutlinedButton(onPressed: onDisable, child: const Text('停用')),
        OutlinedButton(onPressed: onEdit, child: const Text('编辑')),
        OutlinedButton(onPressed: onDelete, child: const Text('删除')),
      ],
    );
  }
}

class _RegionTable extends StatelessWidget {
  const _RegionTable({
    required this.rows,
    required this.selected,
    required this.allSelected,
    required this.onToggleAll,
    required this.onToggleRow,
    required this.onRowAction,
    required this.onUpload,
  });

  final List<RegionCountry> rows;
  final Set<String> selected;
  final bool allSelected;
  final VoidCallback onToggleAll;
  final ValueChanged<String> onToggleRow;
  final void Function(RegionCountry, String) onRowAction;
  final ValueChanged<RegionCountry> onUpload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth > _regionTableMinWidth
              ? constraints.maxWidth
              : _regionTableMinWidth;
          return SingleChildScrollView(
            key: const ValueKey('region-table-horizontal-scroll'),
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: width,
              child: Column(
                children: [
                  _RegionTableHeader(
                    allSelected: allSelected,
                    onToggleAll: onToggleAll,
                  ),
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                  Expanded(
                    child: rows.isEmpty
                        ? const Center(child: Text('无匹配地区'))
                        : ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: rows.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.7),
                            ),
                            itemBuilder: (context, index) {
                              final region = rows[index];
                              return _RegionRow(
                                region: region,
                                selected: selected.contains(region.code2),
                                onToggle: () => onToggleRow(region.code2),
                                onAction: (action) =>
                                    onRowAction(region, action),
                                onUpload: () => onUpload(region),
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

class _RegionTableHeader extends StatelessWidget {
  const _RegionTableHeader({
    required this.allSelected,
    required this.onToggleAll,
  });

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
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
      color: theme.colorScheme.surfaceContainerLow,
      child: Row(
        children: [
          SizedBox(
            width: _regionCheckboxWidth,
            child: Checkbox(
              value: allSelected,
              onChanged: (_) => onToggleAll(),
              visualDensity: VisualDensity.compact,
            ),
          ),
          SizedBox(
            width: _regionNameWidth,
            child: _HeaderCount(label: '地区&国家简称(i18n)', count: 4),
          ),
          SizedBox(
            width: _regionLocalCodeWidth,
            child: Text('本地化代码', style: style),
          ),
          SizedBox(
            width: _regionLocalNameWidth,
            child: Text('本地化名称', style: style),
          ),
          SizedBox(
            width: _regionShortCodeWidth,
            child: _HeaderCount(label: '两字母', count: 5),
          ),
          SizedBox(
            width: _regionShortCodeWidth,
            child: _HeaderCount(label: '三字母', count: 5),
          ),
          SizedBox(
            width: _regionNumberCodeWidth,
            child: _HeaderCount(label: '数字代码', count: 5),
          ),
          SizedBox(
            width: _regionDialCodeWidth,
            child: _HeaderCount(label: '国际冠码', count: 10),
          ),
          SizedBox(
            width: _regionPhoneAreaWidth,
            child: _HeaderCount(label: '国际电话区', count: 11),
          ),
          SizedBox(
            width: _regionPostalWidth,
            child: _HeaderCount(label: '国际邮编', count: 12),
          ),
          SizedBox(
            width: _regionDomainWidth,
            child: _HeaderCount(label: '国际域名', count: 13),
          ),
          SizedBox(
            width: _regionContinentWidth,
            child: _HeaderCount(label: '大洲代码', count: 14),
          ),
          SizedBox(
            width: _regionCoordinatesWidth,
            child: Text('坐标文件', style: style),
          ),
          SizedBox(
            width: _regionActionsWidth,
            child: Text('操作', style: style),
          ),
        ],
      ),
    );
  }
}

class _HeaderCount extends StatelessWidget {
  const _HeaderCount({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            borderRadius: BorderRadius.circular(3),
          ),
          child: Text(
            '$count',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimary,
              fontSize: 9,
            ),
          ),
        ),
      ],
    );
  }
}

class _RegionRow extends StatelessWidget {
  const _RegionRow({
    required this.region,
    required this.selected,
    required this.onToggle,
    required this.onAction,
    required this.onUpload,
  });

  final RegionCountry region;
  final bool selected;
  final VoidCallback onToggle;
  final ValueChanged<String> onAction;
  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
          : Colors.transparent,
      child: Container(
        height: 66,
        padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
        child: Row(
          children: [
            SizedBox(
              width: _regionCheckboxWidth,
              child: Checkbox(
                value: selected,
                onChanged: (_) => onToggle(),
                visualDensity: VisualDensity.compact,
              ),
            ),
            SizedBox(
              width: _regionNameWidth,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    region.zhName,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: region.enabled
                              ? Theme.of(context)
                                        .extension<RuQiThemeExtension>()
                                        ?.success ??
                                    theme.colorScheme.primary
                              : theme.colorScheme.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        region.enabled ? '已启用' : '已停用',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: region.enabled
                              ? Theme.of(context)
                                        .extension<RuQiThemeExtension>()
                                        ?.success ??
                                    theme.colorScheme.primary
                              : theme.colorScheme.error,
                        ),
                      ),
                    ],
                  ),
                  if (region.translationCount < 4)
                    Text(
                      '本地化尚未完成录入',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                        fontSize: 9,
                      ),
                    ),
                ],
              ),
            ),
            _Cell(width: _regionLocalCodeWidth, text: region.localCode),
            _Cell(width: _regionLocalNameWidth, text: region.localName),
            _Cell(width: _regionShortCodeWidth, text: region.code2),
            _Cell(width: _regionShortCodeWidth, text: region.code3),
            _Cell(width: _regionNumberCodeWidth, text: region.codeNum),
            _Cell(width: _regionDialCodeWidth, text: region.dialCode),
            _Cell(width: _regionPhoneAreaWidth, text: region.phoneArea),
            _Cell(width: _regionPostalWidth, text: region.postalCode),
            _Cell(width: _regionDomainWidth, text: region.domain),
            _Cell(width: _regionContinentWidth, text: region.continent),
            SizedBox(
              width: _regionCoordinatesWidth,
              child: TextButton(
                onPressed: onUpload,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('上传文件'),
              ),
            ),
            SizedBox(
              width: _regionActionsWidth,
              child: RuQiRowActionsMenu(
                actions: [
                  RuQiRowAction('编辑', () => onAction('编辑')),
                  RuQiRowAction('行政区域', () => onAction('行政区域')),
                  RuQiRowAction('多语言', () => onAction('多语言')),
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

class _Cell extends StatelessWidget {
  const _Cell({required this.width, required this.text});

  final double width;
  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    );
  }
}
