import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'menu_create_dialog.dart';
import 'menu_delete_confirm_dialog.dart';
import 'menu_models.dart';
import 'menu_toast.dart';

const _menuNameWidth = 250.0;
const _menuLanguageWidth = 120.0;
const _menuTypeWidth = 76.0;
const _menuIconWidth = 96.0;
const _menuComponentWidth = 176.0;
const _menuPermissionWidth = 176.0;
const _menuUrlWidth = 156.0;
const _menuSortWidth = 48.0;
const _menuBufferWidth = 48.0;
const _menuActionsWidth = 214.0;
const _menuTableMinWidth =
    _menuNameWidth +
    _menuLanguageWidth +
    _menuTypeWidth +
    _menuIconWidth +
    _menuComponentWidth +
    _menuPermissionWidth +
    _menuUrlWidth +
    _menuSortWidth +
    _menuBufferWidth +
    _menuActionsWidth +
    56;

/// 菜单板块业务正文：左侧菜单树 + 右侧菜单编辑面板。
class MenusBody extends StatefulWidget {
  const MenusBody({super.key, this.applicationId = 'platform-system'});

  final String applicationId;

  @override
  State<MenusBody> createState() => _MenusBodyState();
}

class _MenusBodyState extends State<MenusBody> {
  late List<MenuItem> _items;
  final Set<int> _expanded = {};
  String _query = '';
  String _type = '全部类型';
  String _translationLanguage = 'English';
  int? _selectedIndex;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  @override
  void didUpdateWidget(covariant MenusBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.applicationId != widget.applicationId) {
      _loadItems();
    }
  }

  void _loadItems() {
    _items = [...menuItemsForApplication(widget.applicationId)];
    _selectedIndex = null;
    _expanded
      ..clear()
      ..addAll(_rootIndexesWithChildren());
  }

  Set<int> _rootIndexesWithChildren() {
    final parents = {
      for (final item in _items)
        if (item.parent != '根目录') item.parent,
    };
    return {
      for (final (index, item) in _items.indexed)
        if (parents.contains(item.name)) index,
    };
  }

  List<_MenuNode> _buildTree() {
    final nodes = <_MenuNode>[];
    final visited = <int>{};

    _MenuNode build(int index) {
      visited.add(index);
      final item = _items[index];
      final children = <_MenuNode>[
        for (final (childIndex, child) in _items.indexed)
          if (childIndex != index &&
              !visited.contains(childIndex) &&
              child.parent == item.name)
            build(childIndex),
      ];
      return _MenuNode(index: index, item: item, children: children);
    }

    for (final (index, item) in _items.indexed) {
      if (item.parent == '根目录') {
        nodes.add(build(index));
      }
    }
    for (final (index, _) in _items.indexed) {
      if (!visited.contains(index)) {
        nodes.add(build(index));
      }
    }
    return nodes;
  }

  List<_MenuRowData> _rows(List<_MenuNode> nodes, {int depth = 0}) {
    final rows = <_MenuRowData>[];
    for (final node in nodes) {
      rows.add(
        _MenuRowData(
          node: node,
          depth: depth,
          expanded: _expanded.contains(node.index),
        ),
      );
      if (node.children.isNotEmpty && _expanded.contains(node.index)) {
        rows.addAll(_rows(node.children, depth: depth + 1));
      }
    }
    return rows;
  }

  List<_MenuRowData> _filteredRows() {
    final normalized = _query.trim().toLowerCase();
    if (normalized.isEmpty && _type == '全部类型') {
      return _rows(_buildTree());
    }
    return [
      for (final (index, item) in _items.indexed)
        if ((_type == '全部类型' || item.type == _type) &&
            (normalized.isEmpty ||
                item.name.toLowerCase().contains(normalized) ||
                item.componentPath.toLowerCase().contains(normalized) ||
                item.permissionKey.toLowerCase().contains(normalized)))
          _MenuRowData(
            node: _MenuNode(index: index, item: item, children: const []),
            depth: 0,
            expanded: false,
          ),
    ];
  }

  void _toggleNode(int index) {
    setState(() {
      if (!_expanded.remove(index)) {
        _expanded.add(index);
      }
    });
  }

  void _expandAll() {
    setState(() {
      _expanded
        ..clear()
        ..addAll(_rootIndexesWithChildren());
    });
  }

  void _collapseAll() {
    setState(_expanded.clear);
  }

  void _selectRow(int index) {
    setState(() => _selectedIndex = index);
  }

  Future<void> _addRoot() async {
    final created = await showMenuCreateDialog(
      context,
      menuOptions: [for (final item in _items) item.name],
      initialType: '顶菜单',
    );
    if (created == null || !mounted) return;
    setState(() {
      _items.add(created);
      _selectedIndex = _items.length - 1;
    });
    showMenuToast(context, '菜单已添加');
  }

  Future<void> _addChild(int index) async {
    final parent = _items[index].name;
    final created = await showMenuCreateDialog(
      context,
      menuOptions: [for (final item in _items) item.name],
      parent: parent,
      initialType: '左菜单',
    );
    if (created == null || !mounted) return;
    setState(() {
      _items.add(created);
      _expanded.add(index);
      _selectedIndex = _items.length - 1;
    });
    showMenuToast(context, '子菜单已添加');
  }

  void _saveItem(MenuItem item) {
    setState(() {
      if (_selectedIndex case final index?) {
        _items[index] = item;
      } else {
        _items.add(item);
        _selectedIndex = _items.length - 1;
      }
    });
    showMenuToast(context, '菜单已保存');
  }

  void _cancelEdit() {
    setState(() => _selectedIndex = null);
  }

  Future<void> _deleteItem(int index) async {
    final item = _items[index];
    final confirmed = await showMenuDeleteConfirm(context, item);
    if (confirmed != true || !mounted) {
      return;
    }
    final parentNames = <String>{item.name};
    var changed = true;
    while (changed) {
      changed = false;
      for (final child in _items) {
        if (parentNames.contains(child.parent) && parentNames.add(child.name)) {
          changed = true;
        }
      }
    }
    setState(() {
      _items.removeWhere(
        (candidate) =>
            candidate.name == item.name ||
            parentNames.contains(candidate.name) && candidate.parent != '根目录',
      );
      _selectedIndex = null;
    });
    showMenuToast(context, '已删除菜单 ${item.name}');
  }

  @override
  Widget build(BuildContext context) {
    final rows = _filteredRows();
    final leftCount = _items.where((item) => item.type == '左菜单').length;
    final buttonCount = _items.where((item) => item.type == '按钮').length;
    final selectedItem = _selectedIndex == null
        ? null
        : _items[_selectedIndex!];

    return Padding(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MenuSummary(
            total: _items.length,
            leftCount: leftCount,
            buttonCount: buttonCount,
          ),
          const SizedBox(height: RuQiSpacing.md),
          _MenuToolbar(
            type: _type,
            onQueryChanged: (value) => setState(() => _query = value),
            onTypeChanged: (value) => setState(() => _type = value),
            onExpandAll: _expandAll,
            onCollapseAll: _collapseAll,
            onAdd: _addRoot,
          ),
          const SizedBox(height: RuQiSpacing.md),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final editorWidth = (constraints.maxWidth * 0.32).clamp(
                  340.0,
                  430.0,
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: _MenuListCard(
                        rows: rows,
                        selectedIndex: _selectedIndex,
                        translationLanguage: _translationLanguage,
                        onTranslationLanguageChanged: (value) {
                          setState(() => _translationLanguage = value);
                        },
                        onToggle: _toggleNode,
                        onSelected: _selectRow,
                        onEdit: _selectRow,
                        onAddChild: _addChild,
                        onDelete: _deleteItem,
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    SizedBox(
                      width: editorWidth,
                      child: _MenuEditorPanel(
                        key: ValueKey(
                          'menu-editor-${widget.applicationId}-'
                          '${_selectedIndex ?? 'new'}',
                        ),
                        item: selectedItem,
                        menuOptions: [
                          '根目录',
                          for (final item in _items) item.name,
                        ],
                        onAdd: () => _addRoot(),
                        onCancel: _cancelEdit,
                        onConfirm: _saveItem,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuNode {
  const _MenuNode({
    required this.index,
    required this.item,
    required this.children,
  });

  final int index;
  final MenuItem item;
  final List<_MenuNode> children;
}

class _MenuRowData {
  const _MenuRowData({
    required this.node,
    required this.depth,
    required this.expanded,
  });

  final _MenuNode node;
  final int depth;
  final bool expanded;
}

class _MenuSummary extends StatelessWidget {
  const _MenuSummary({
    required this.total,
    required this.leftCount,
    required this.buttonCount,
  });

  final int total;
  final int leftCount;
  final int buttonCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.md,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '共 $total 项，其中左菜单 $leftCount 项、按钮 $buttonCount 项',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: RuQiSpacing.xxs),
          Text(
            '点击左侧菜单行即可在右侧编辑，修改后保存立即生效。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuToolbar extends StatelessWidget {
  const _MenuToolbar({
    required this.type,
    required this.onQueryChanged,
    required this.onTypeChanged,
    required this.onExpandAll,
    required this.onCollapseAll,
    required this.onAdd,
  });

  final String type;
  final ValueChanged<String> onQueryChanged;
  final ValueChanged<String> onTypeChanged;
  final VoidCallback onExpandAll;
  final VoidCallback onCollapseAll;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: RuQiSearchField(
            hintText: '搜索名称、路径或权限标识',
            onChanged: onQueryChanged,
          ),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        SizedBox(
          width: 136,
          child: RuQiFilterDropdown<String>(
            value: type,
            items: [
              for (final option in const ['全部类型', '顶菜单', '左菜单', '按钮'])
                DropdownMenuItem(value: option, child: Text(option)),
            ],
            onChanged: (value) {
              if (value != null) onTypeChanged(value);
            },
          ),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        OutlinedButton.icon(
          onPressed: onExpandAll,
          icon: const Icon(Icons.unfold_more_rounded, size: 17),
          label: const Text('展开全部'),
        ),
        const SizedBox(width: RuQiSpacing.xs),
        OutlinedButton.icon(
          onPressed: onCollapseAll,
          icon: const Icon(Icons.unfold_less_rounded, size: 17),
          label: const Text('收起全部'),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add_rounded, size: 17),
          label: const Text('新增'),
        ),
      ],
    );
  }
}

class _MenuListCard extends StatelessWidget {
  const _MenuListCard({
    required this.rows,
    required this.selectedIndex,
    required this.translationLanguage,
    required this.onTranslationLanguageChanged,
    required this.onToggle,
    required this.onSelected,
    required this.onEdit,
    required this.onAddChild,
    required this.onDelete,
  });

  final List<_MenuRowData> rows;
  final int? selectedIndex;
  final String translationLanguage;
  final ValueChanged<String> onTranslationLanguageChanged;
  final ValueChanged<int> onToggle;
  final ValueChanged<int> onSelected;
  final ValueChanged<int> onEdit;
  final ValueChanged<int> onAddChild;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tableWidth = constraints.maxWidth > _menuTableMinWidth
              ? constraints.maxWidth
              : _menuTableMinWidth;
          return SingleChildScrollView(
            key: const ValueKey('menu-table-horizontal-scroll'),
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: tableWidth,
              child: Column(
                children: [
                  _MenuTableHeader(
                    language: translationLanguage,
                    onLanguageChanged: onTranslationLanguageChanged,
                  ),
                  Divider(height: 1, color: theme.colorScheme.outlineVariant),
                  Expanded(
                    child: rows.isEmpty
                        ? const Center(child: Text('无匹配菜单'))
                        : ListView.separated(
                            padding: EdgeInsets.zero,
                            itemCount: rows.length,
                            separatorBuilder: (_, _) => Divider(
                              height: 1,
                              color: theme.colorScheme.outlineVariant
                                  .withValues(alpha: 0.7),
                            ),
                            itemBuilder: (context, index) {
                              final row = rows[index];
                              return _MenuListRow(
                                data: row,
                                selected: row.node.index == selectedIndex,
                                translationLanguage: translationLanguage,
                                onToggle: () => onToggle(row.node.index),
                                onSelected: () => onSelected(row.node.index),
                                onEdit: () => onEdit(row.node.index),
                                onAddChild: () => onAddChild(row.node.index),
                                onDelete: () => onDelete(row.node.index),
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

class _MenuTableHeader extends StatelessWidget {
  const _MenuTableHeader({
    required this.language,
    required this.onLanguageChanged,
  });

  final String language;
  final ValueChanged<String> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Container(
      height: 46,
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.md),
      child: Row(
        children: [
          SizedBox(
            width: _menuNameWidth,
            child: Text('名称', style: style),
          ),
          SizedBox(
            width: _menuLanguageWidth,
            child: RuQiFilterDropdown<String>(
              value: language,
              items: [
                for (final option in const [
                  'English',
                  'Tiếng Việt',
                  'Français',
                  '中文',
                ])
                  DropdownMenuItem(value: option, child: Text(option)),
              ],
              onChanged: (value) {
                if (value != null) onLanguageChanged(value);
              },
            ),
          ),
          const SizedBox(width: RuQiSpacing.sm),
          SizedBox(
            width: _menuTypeWidth,
            child: Text('类型', style: style),
          ),
          SizedBox(
            width: _menuIconWidth,
            child: Text('图标', style: style),
          ),
          SizedBox(
            width: _menuComponentWidth,
            child: Text('组件路径', style: style),
          ),
          SizedBox(
            width: _menuPermissionWidth,
            child: Text('权限标识', style: style),
          ),
          SizedBox(
            width: _menuUrlWidth,
            child: Text('网页URL', style: style),
          ),
          SizedBox(
            width: _menuSortWidth,
            child: Text('排序', style: style),
          ),
          SizedBox(
            width: _menuBufferWidth,
            child: Text('缓冲', style: style),
          ),
          SizedBox(
            width: _menuActionsWidth,
            child: Text('操作', style: style),
          ),
        ],
      ),
    );
  }
}

class _MenuListRow extends StatelessWidget {
  const _MenuListRow({
    required this.data,
    required this.selected,
    required this.translationLanguage,
    required this.onToggle,
    required this.onSelected,
    required this.onEdit,
    required this.onAddChild,
    required this.onDelete,
  });

  final _MenuRowData data;
  final bool selected;
  final String translationLanguage;
  final VoidCallback onToggle;
  final VoidCallback onSelected;
  final VoidCallback onEdit;
  final VoidCallback onAddChild;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = data.node.item;
    final hasChildren = data.node.children.isNotEmpty;
    final translation = switch (translationLanguage) {
      'English' => item.nameEn,
      'Tiếng Việt' => item.nameVi,
      'Français' => item.nameFr,
      _ => item.name,
    };
    final untranslated = translation.trim().isEmpty;
    return Material(
      color: selected
          ? theme.colorScheme.primaryContainer.withValues(alpha: 0.55)
          : Colors.transparent,
      child: InkWell(
        onTap: onSelected,
        child: Container(
          constraints: const BoxConstraints(minHeight: 64),
          padding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.md,
            vertical: RuQiSpacing.xs,
          ),
          child: Row(
            children: [
              SizedBox(
                width: _menuNameWidth,
                child: Row(
                  children: [
                    SizedBox(
                      width: data.depth > 3 ? 72.0 : 22.0 + data.depth * 18.0,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: hasChildren
                            ? IconButton(
                                onPressed: onToggle,
                                tooltip: data.expanded ? '收起' : '展开',
                                icon: Icon(
                                  data.expanded
                                      ? Icons.keyboard_arrow_down_rounded
                                      : Icons.keyboard_arrow_right_rounded,
                                  size: 18,
                                ),
                                visualDensity: VisualDensity.compact,
                                constraints: const BoxConstraints.tightFor(
                                  width: 22,
                                  height: 30,
                                ),
                                padding: EdgeInsets.zero,
                              )
                            : null,
                      ),
                    ),
                    Icon(
                      item.type == '按钮'
                          ? Icons.smart_button_outlined
                          : Icons.segment_rounded,
                      size: 17,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: _menuLanguageWidth,
                child: Text(
                  untranslated ? '未翻译' : translation,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: untranslated
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurface,
                    fontWeight: untranslated
                        ? FontWeight.w500
                        : FontWeight.w400,
                  ),
                ),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              SizedBox(
                width: _menuTypeWidth,
                child: Text(item.type, style: theme.textTheme.bodySmall),
              ),
              SizedBox(
                width: _menuIconWidth,
                child: Text(
                  item.icon.isEmpty ? '--' : item.icon,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(
                width: _menuComponentWidth,
                child: Text(
                  item.componentPath.isEmpty ? '--' : item.componentPath,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(
                width: _menuPermissionWidth,
                child: Text(
                  item.permissionKey.isEmpty ? '--' : item.permissionKey,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(
                width: _menuUrlWidth,
                child: Text(
                  item.url.isEmpty ? '--' : item.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              SizedBox(
                width: _menuSortWidth,
                child: Text('${item.sort}', style: theme.textTheme.bodySmall),
              ),
              SizedBox(
                width: _menuBufferWidth,
                child: Text(
                  item.hidden ? '是' : '否',
                  style: theme.textTheme.bodySmall,
                ),
              ),
              SizedBox(
                width: _menuActionsWidth,
                child: Row(
                  children: [
                    _RowAction(label: '编辑', onTap: onEdit),
                    _RowAction(label: '新增子项', onTap: onAddChild),
                    _RowAction(label: '删除', onTap: onDelete),
                    const Spacer(),
                    Tooltip(
                      message: '移动',
                      child: MouseRegion(
                        cursor: SystemMouseCursors.move,
                        child: Padding(
                          padding: const EdgeInsets.all(RuQiSpacing.xs),
                          child: Icon(
                            Icons.drag_indicator_rounded,
                            size: 18,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RowAction extends StatelessWidget {
  const _RowAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 30),
        padding: const EdgeInsets.symmetric(horizontal: 5),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label, style: const TextStyle(fontSize: 11)),
    );
  }
}

class _MenuEditorPanel extends StatelessWidget {
  const _MenuEditorPanel({
    super.key,
    required this.item,
    required this.menuOptions,
    required this.onAdd,
    required this.onCancel,
    required this.onConfirm,
  });

  final MenuItem? item;
  final List<String> menuOptions;
  final VoidCallback onAdd;
  final VoidCallback onCancel;
  final ValueChanged<MenuItem> onConfirm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = item != null;
    final title = editing ? '编辑菜单' : '新增菜单';
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.lg,
              RuQiSpacing.md,
              RuQiSpacing.lg,
              RuQiSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              border: Border(
                top: BorderSide(color: theme.colorScheme.primary, width: 2),
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xxs),
                Text(
                  '修改后保存立即生效',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: editing
                ? _MenuEditorForm(
                    item: item,
                    parent: item?.parent ?? '根目录',
                    menuOptions: menuOptions,
                    onCancel: onCancel,
                    onConfirm: onConfirm,
                  )
                : _MenuEditorEmpty(onAdd: onAdd),
          ),
        ],
      ),
    );
  }
}

class _MenuEditorEmpty extends StatelessWidget {
  const _MenuEditorEmpty({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.edit_note_rounded,
            size: 44,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: RuQiSpacing.md),
          Text(
            '从左侧点击一个菜单开始编辑',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          OutlinedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 17),
            label: const Text('新增菜单'),
          ),
        ],
      ),
    );
  }
}

class _MenuEditorForm extends StatefulWidget {
  const _MenuEditorForm({
    required this.item,
    required this.parent,
    required this.menuOptions,
    required this.onCancel,
    required this.onConfirm,
  });

  final MenuItem? item;
  final String parent;
  final List<String> menuOptions;
  final VoidCallback onCancel;
  final ValueChanged<MenuItem> onConfirm;

  @override
  State<_MenuEditorForm> createState() => _MenuEditorFormState();
}

class _MenuEditorFormState extends State<_MenuEditorForm> {
  late final TextEditingController _name;
  late final TextEditingController _nameEn;
  late final TextEditingController _nameVi;
  late final TextEditingController _nameFr;
  late final TextEditingController _icon;
  late final TextEditingController _url;
  late final TextEditingController _componentPath;
  late final TextEditingController _permissionKey;
  late final TextEditingController _sort;
  late String _parent;
  late String _type;
  late bool _hidden;
  late bool _leaf;
  bool _showHeader = false;
  bool _buffer = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _name = TextEditingController(text: item?.name ?? '');
    _nameEn = TextEditingController(text: item?.nameEn ?? '');
    _nameVi = TextEditingController(text: item?.nameVi ?? '');
    _nameFr = TextEditingController(text: item?.nameFr ?? '');
    _icon = TextEditingController(text: item?.icon ?? '');
    _url = TextEditingController(text: item?.url ?? '');
    _componentPath = TextEditingController(text: item?.componentPath ?? '');
    _permissionKey = TextEditingController(text: item?.permissionKey ?? '');
    _sort = TextEditingController(text: '${item?.sort ?? 0}');
    _parent = widget.parent;
    _type = item?.type ?? '左菜单';
    _hidden = item?.hidden ?? false;
    _leaf = item?.leaf ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _nameEn.dispose();
    _nameVi.dispose();
    _nameFr.dispose();
    _icon.dispose();
    _url.dispose();
    _componentPath.dispose();
    _permissionKey.dispose();
    _sort.dispose();
    super.dispose();
  }

  void _confirm() {
    final current = widget.item;
    final item = MenuItem(
      name: _name.text.trim(),
      type: _type,
      parent: _parent,
      sort: int.tryParse(_sort.text) ?? 0,
      icon: _icon.text.trim(),
      componentPath: _componentPath.text.trim(),
      permissionKey: _permissionKey.text.trim(),
      url: _url.text.trim(),
      nameEn: _nameEn.text.trim(),
      nameVi: _nameVi.text.trim(),
      nameFr: _nameFr.text.trim(),
      hidden: _hidden,
      leaf: _leaf,
    );
    widget.onConfirm(current == null ? item : item);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parentOptions = {'根目录', ...widget.menuOptions}.toList();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _FormSectionTitle('菜单基础信息'),
                const SizedBox(height: RuQiSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: parentOptions.contains(_parent)
                      ? _parent
                      : '根目录',
                  decoration: const InputDecoration(labelText: '* 上级菜单'),
                  items: [
                    for (final option in parentOptions)
                      DropdownMenuItem(value: option, child: Text(option)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _parent = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                Text(
                  '* 类型',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xs),
                Align(
                  alignment: Alignment.centerLeft,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: '左菜单', label: Text('左菜单')),
                      ButtonSegment(value: '按钮', label: Text('按钮')),
                    ],
                    selected: {_type},
                    onSelectionChanged: (selection) {
                      setState(() => _type = selection.first);
                    },
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                const _FormSectionTitle('菜单名称多语言'),
                const SizedBox(height: RuQiSpacing.xs),
                Text(
                  '中文为必填；英文、越南语、法文留空时回退中文名称。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: '* 中文',
                          hintText: '菜单名称',
                        ),
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _nameEn,
                        decoration: const InputDecoration(
                          labelText: 'EN · English',
                          hintText: '可选名称',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _nameVi,
                        decoration: const InputDecoration(
                          labelText: 'VI · Tiếng Việt',
                          hintText: '可选名称',
                        ),
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: TextField(
                        controller: _nameFr,
                        decoration: const InputDecoration(
                          labelText: 'FR · Français',
                          hintText: '可选名称',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.lg),
                const _FormSectionTitle('显示与行为'),
                const SizedBox(height: RuQiSpacing.sm),
                TextField(
                  controller: _icon,
                  decoration: const InputDecoration(
                    labelText: '图标',
                    hintText: '如 HomeFilled',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                _YesNoField(
                  label: '* 是否隐藏',
                  value: _hidden,
                  onChanged: (value) => setState(() => _hidden = value),
                ),
                _YesNoField(
                  label: '* 是否单个',
                  value: _leaf,
                  onChanged: (value) => setState(() => _leaf = value),
                ),
                _YesNoField(
                  label: '* 是否头部显示',
                  value: _showHeader,
                  onChanged: (value) => setState(() => _showHeader = value),
                ),
                _YesNoField(
                  label: '* 缓冲',
                  value: _buffer,
                  onChanged: (value) => setState(() => _buffer = value),
                ),
                const SizedBox(height: RuQiSpacing.md),
                const _FormSectionTitle('路由信息'),
                const SizedBox(height: RuQiSpacing.sm),
                TextField(
                  controller: _url,
                  decoration: const InputDecoration(
                    labelText: '* 网页URL',
                    hintText: '/home',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                TextField(
                  controller: _componentPath,
                  decoration: const InputDecoration(
                    labelText: '* 组件路径',
                    hintText: '/layout/layout',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                TextField(
                  controller: _permissionKey,
                  decoration: const InputDecoration(
                    labelText: '权限标识',
                    hintText: '如 system:menu',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                TextField(
                  controller: _sort,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '* 排序',
                    hintText: '0',
                  ),
                ),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.lg,
            vertical: RuQiSpacing.sm,
          ),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(onPressed: widget.onCancel, child: const Text('取消')),
              const SizedBox(width: RuQiSpacing.xs),
              FilledButton(onPressed: _confirm, child: const Text('确认')),
            ],
          ),
        ),
      ],
    );
  }
}

class _FormSectionTitle extends StatelessWidget {
  const _FormSectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _YesNoField extends StatelessWidget {
  const _YesNoField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RuQiSpacing.xxs),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          SizedBox(
            width: 160,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: true, label: Text('是')),
                ButtonSegment(value: false, label: Text('否')),
              ],
              selected: {value},
              onSelectionChanged: (selection) => onChanged(selection.first),
            ),
          ),
        ],
      ),
    );
  }
}
