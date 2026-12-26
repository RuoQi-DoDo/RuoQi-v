// 运营后台左侧菜单面板（手写，勿被 rp2flutter 生成逻辑覆盖）。
//
// 左侧菜单为树形导航：一级为板块；二级为页面或菜单分组；三级为分组内页面。
// 财务管理按“客户资金 / 外部收支”分组，其余板块保持板块 → 页面两级结构。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../console/shell/platform_sidebar.dart';
import 'operations_nav.dart';

/// 商业运营控制台左侧菜单沿用平台主控制台宽度。
const double operationsSidebarWidth = platformConsoleSidebarWidth;

/// 树形菜单节点：板块与菜单分组均为 item 为 null 的容器节点，叶子节点对应真实业务页。
class _TreeNode {
  const _TreeNode(this.title, this.item, this.children, this.path);

  final String title;
  final OperationsNavItem? item;
  final List<_TreeNode> children;

  /// 节点路径前缀，用于展开状态跟踪。
  final String path;
}

/// 全量菜单树：一级为板块，二级可为页面或菜单分组，三级为分组内页面。
List<_TreeNode> _buildFullTree() {
  return [
    for (final s in operationsNavSections)
      _TreeNode(s.label, null, _buildSectionChildren(s), s.label),
  ];
}

List<_TreeNode> _buildSectionChildren(OperationsNavSection section) {
  final children = <_TreeNode>[];
  final groupedItems = <String, List<OperationsNavItem>>{};
  for (final item in section.items) {
    if (item.groupLabel.isEmpty) {
      children.add(
        _TreeNode(item.label, item, const [], '${section.label}/${item.id}'),
      );
      continue;
    }
    groupedItems.putIfAbsent(item.groupLabel, () => []).add(item);
  }
  for (final group in groupedItems.entries) {
    final groupPath = '${section.label}/${group.key}';
    children.add(
      _TreeNode(group.key, null, [
        for (final item in group.value)
          _TreeNode(item.label, item, const [], '$groupPath/${item.id}'),
      ], groupPath),
    );
  }
  return children;
}

/// 搜索过滤：节点自身或任意子孙命中时保留，命中子树的祖先一并保留。
List<_TreeNode> _filterTree(List<_TreeNode> nodes, String query) {
  if (query.isEmpty) {
    return nodes;
  }
  final filtered = <_TreeNode>[];
  for (final node in nodes) {
    if (node.title.contains(query)) {
      filtered.add(node);
      continue;
    }
    final children = _filterTree(node.children, query);
    if (children.isNotEmpty) {
      filtered.add(_TreeNode(node.title, node.item, children, node.path));
    }
  }
  return filtered;
}

class OperationsSidebar extends StatefulWidget {
  const OperationsSidebar({
    super.key,
    required this.selectedId,
    required this.onSelected,
  });

  /// 当前选中的页面标题（用于高亮）。
  final String? selectedId;

  /// 点击菜单项时回调（由弹窗在右侧内容区展示对应页面）。
  final ValueChanged<OperationsNavItem> onSelected;

  @override
  State<OperationsSidebar> createState() => _OperationsSidebarState();
}

class _OperationsSidebarState extends State<OperationsSidebar> {
  String _query = '';

  /// 已展开的板块路径；默认只展开包含当前选中页的板块，之后允许多组同时展开。
  late Set<String> _expandedSections;

  Set<String> _expandedPathsForLabel(String? label) {
    if (label == null) return const {};
    final expanded = <String>{};
    bool visit(_TreeNode node, List<String> ancestors) {
      if (node.item?.label == label) {
        expanded.addAll(ancestors);
        return true;
      }
      final nextAncestors = [...ancestors, node.path];
      for (final child in node.children) {
        if (visit(child, nextAncestors)) {
          return true;
        }
      }
      return false;
    }

    for (final node in _buildFullTree()) {
      if (visit(node, const [])) break;
    }
    return expanded;
  }

  @override
  void initState() {
    super.initState();
    _expandedSections = _expandedPathsForLabel(widget.selectedId);
  }

  @override
  void didUpdateWidget(covariant OperationsSidebar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedId != widget.selectedId) {
      _expandedSections.addAll(_expandedPathsForLabel(widget.selectedId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final roots = _filterTree(_buildFullTree(), _query);

    return Container(
      width: operationsSidebarWidth,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          right: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.lg,
              RuQiSpacing.md,
              RuQiSpacing.lg,
              RuQiSpacing.sm,
            ),
            child: RuQiSearchField(
              hintText: '搜索菜单',
              onChanged: (value) => setState(() => _query = value.trim()),
            ),
          ),
          Divider(height: 1, color: theme.colorScheme.outlineVariant),
          Expanded(
            child: roots.isEmpty
                ? const Center(
                    child: Text('无匹配菜单', style: TextStyle(fontSize: 14)),
                  )
                : ScrollConfiguration(
                    key: const ValueKey('operations-sidebar-scroll'),
                    behavior: ScrollConfiguration.of(context)
                        .copyWith(scrollbars: false),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        for (final node in roots) ..._buildRows(node, 0),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildRows(_TreeNode node, int depth) {
    final theme = Theme.of(context);
    final hasChildren = node.children.isNotEmpty;
    // 搜索时强制展开，方便查看命中项。
    final expanded = _isExpanded(node);
    final isSection = node.item == null && hasChildren;
    final selected = node.item?.label == widget.selectedId;
    return [
      InkWell(
        onTap: () => _onNodeTap(node, expanded, isSection),
        child: Container(
          height: 40,
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.only(left: 12.0 + depth * 20),
          color: selected
              ? theme.colorScheme.primaryContainer
              : Colors.transparent,
          child: Row(
            children: [
              SizedBox(
                width: 22,
                child: hasChildren
                    ? Icon(
                        expanded ? Icons.expand_more : Icons.chevron_right,
                        size: 16,
                        color: selected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      )
                    : null,
              ),
              const SizedBox(width: 2),
              Expanded(
                child: Text(
                  node.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface,
                    fontWeight: isSection || selected
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      if (hasChildren && expanded)
        for (final child in node.children) ..._buildRows(child, depth + 1),
    ];
  }

  bool _isExpanded(_TreeNode node) {
    if (_query.isNotEmpty) {
      return true;
    }
    final isSection = node.item == null && node.children.isNotEmpty;
    if (isSection) {
      return _expandedSections.contains(node.path);
    }
    return true;
  }

  void _onNodeTap(_TreeNode node, bool expanded, bool isSection) {
    final item = node.item;
    if (item != null) {
      widget.onSelected(item);
    }
    if (node.children.isEmpty) {
      return;
    }
    final firstLeaf = !expanded ? _firstLeafItem(node) : null;
    setState(() {
      if (expanded) {
        _expandedSections.remove(node.path);
      } else {
        _expandedSections.add(node.path);
        if (firstLeaf != null) {
          _expandedSections.addAll(_expandedPathsForLabel(firstLeaf.label));
        }
        // 展开板块组时顺带打开其第一个页面。
        if (isSection) {
          if (firstLeaf != null) widget.onSelected(firstLeaf);
        }
      }
    });
  }

  OperationsNavItem? _firstLeafItem(_TreeNode node) {
    if (node.item != null) return node.item;
    for (final child in node.children) {
      final item = _firstLeafItem(child);
      if (item != null) return item;
    }
    return null;
  }
}
