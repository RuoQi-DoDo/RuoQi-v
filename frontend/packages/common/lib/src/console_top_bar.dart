import 'package:material_ui/material_ui.dart';

import 'brand_mark.dart';
import 'data_source.dart';
import 'theme/buttons.dart';
import 'theme/extension.dart';
import 'theme/tokens.dart';

/// 控制台顶部导航条（规范 §6.7）。
///
/// `surface` 背景 + `onSurface` 文本、高 56、无阴影；
/// 左侧 Logo + 标题，中间板块 Tab（选中项主色 + 下划线指示条），
/// 右侧返回工作台按钮（`button-secondary` 样式）。
///
/// 平台端「系统管理 / 运营后台」与业务端「客户 / 商户 / 伙伴」的弹窗
/// 共用这一条顶栏，保证各端弹窗顶部完全一致。
class ConsoleTopBar extends StatelessWidget {
  const ConsoleTopBar({
    super.key,
    required this.title,
    required this.onExit,
    this.brandLabel = 'RuoQi',
    this.exitTooltip = '返回工作台',
    this.tabs = const [],
    this.sectionIndex = -1,
    this.onSectionSelected,
    this.appLabels = const [],
    this.selectedAppIndex = -1,
    this.onAppSelected,
  });

  /// 控制台名称，如「管理后台」。
  final String title;

  /// 左侧品牌标题；平台端与业务端分别传入自己的产品名称。
  final String brandLabel;

  final VoidCallback onExit;
  final String exitTooltip;

  /// 板块 Tab 标签。
  final List<String> tabs;

  /// 当前选中 Tab 索引。
  final int sectionIndex;

  final ValueChanged<int>? onSectionSelected;

  /// 可切换的应用名称。
  final List<String> appLabels;

  /// 当前应用在 [appLabels] 中的索引。
  final int selectedAppIndex;

  /// 选择目标应用；为空时隐藏应用切换入口。
  final ValueChanged<int>? onAppSelected;

  // 窄屏下先隐藏控制台标题，再缩小品牌区，把空间留给板块导航
  // 和右侧固定操作按钮。
  static const _titleBreakpoint = 720.0;
  static const _brandBreakpoint = 480.0;
  static const _dataSourceCompactBreakpoint = 600.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactBrand = constraints.maxWidth < _brandBreakpoint;
        final showTitle = constraints.maxWidth >= _titleBreakpoint;
        final compactDataSource =
            constraints.maxWidth < _dataSourceCompactBreakpoint;
        return Container(
          height: 56,
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outlineVariant,
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              // 左侧整组（品牌 + 标题 + 板块 Tab）吃掉剩余宽度；返回按钮是
              // 行尾的非 flex 项，始终贴右上角。Tab 区自身可横向滚动，窗口继续
              // 变窄时不会产生 RenderFlex 溢出。
              Expanded(
                child: Row(
                  children: [
                    const SizedBox(width: RuQiSpacing.md),
                    if (onAppSelected != null && appLabels.length > 1) ...[
                      _AppSwitcher(
                        brandLabel: brandLabel,
                        appLabels: appLabels,
                        selectedIndex: selectedAppIndex,
                        onSelected: onAppSelected!,
                        compact: compactBrand,
                      ),
                    ] else if (compactBrand) ...[
                      Tooltip(
                        message: brandLabel,
                        child: RuQiBrandMark(
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                    ] else ...[
                      RuQiBrandMark(color: theme.colorScheme.onSurface),
                      const SizedBox(width: RuQiSpacing.xs),
                      _BrandWordmark(label: brandLabel),
                    ],
                    const SizedBox(width: RuQiSpacing.sm),
                    Container(
                      width: 1,
                      height: 20,
                      color: theme.colorScheme.outlineVariant,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    if (showTitle) ...[
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 160),
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: RuQiSpacing.lg),
                    ],
                    if (tabs.isNotEmpty)
                      Expanded(
                        child: _ConsoleTabs(
                          tabs: tabs,
                          selectedIndex: sectionIndex,
                          onSelected: onSectionSelected,
                        ),
                      ),
                  ],
                ),
              ),
              if (RuoQiDataSourceScope.maybeOf(context)?.showSwitcher ??
                  false) ...[
                Padding(
                  padding: const EdgeInsets.only(left: RuQiSpacing.xs),
                  child: RuoQiDataSourceDevButton(compact: compactDataSource),
                ),
                const SizedBox(width: RuQiSpacing.xs),
              ],
              Padding(
                padding: const EdgeInsets.only(
                  left: RuQiSpacing.sm,
                  right: RuQiSpacing.md,
                ),
                child: IconButton(
                  onPressed: onExit,
                  tooltip: exitTooltip,
                  // 参考微信小程序的“外圆 + 中心圆点”标记。
                  icon: const Icon(
                    Icons.radio_button_checked_rounded,
                    size: 14,
                  ),
                  // 次按钮：默认中性描边，hover / 聚焦才亮主色。
                  style: RuQiButtonStyles.secondary(context).copyWith(
                    minimumSize: const WidgetStatePropertyAll(Size(32, 28)),
                    maximumSize: const WidgetStatePropertyAll(Size(32, 28)),
                    padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                    shape: const WidgetStatePropertyAll(
                      RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ConsoleTabs extends StatefulWidget {
  const _ConsoleTabs({
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int>? onSelected;

  @override
  State<_ConsoleTabs> createState() => _ConsoleTabsState();
}

class _ConsoleTabsState extends State<_ConsoleTabs> {
  static const _tabWidth = 80.0;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _revealSelectedTab();
  }

  @override
  void didUpdateWidget(covariant _ConsoleTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _revealSelectedTab();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// 深链接直接打开末尾板块时，将选中的 Tab 滚入可视区。
  void _revealSelectedTab() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final index = widget.selectedIndex;
      if (index < 0 || index >= widget.tabs.length) return;

      final position = _scrollController.position;
      final tabStart = index * _tabWidth;
      final tabEnd = tabStart + _tabWidth;
      final viewportStart = position.pixels;
      final viewportEnd = viewportStart + position.viewportDimension;
      double? target;
      if (tabStart < viewportStart) {
        target = tabStart;
      } else if (tabEnd > viewportEnd) {
        target = tabEnd - position.viewportDimension;
      }
      if (target == null) return;

      final clamped = target
          .clamp(position.minScrollExtent, position.maxScrollExtent)
          .toDouble();
      if ((clamped - position.pixels).abs() > 0.5) {
        position.jumpTo(clamped);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: const ValueKey('console-top-bar-tabs'),
      controller: _scrollController,
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < widget.tabs.length; i++)
            _ConsoleTab(
              label: widget.tabs[i],
              selected: i == widget.selectedIndex,
              onTap: () => widget.onSelected?.call(i),
            ),
        ],
      ),
    );
  }
}

class _BrandWordmark extends StatelessWidget {
  const _BrandWordmark({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _AppSwitcher extends StatefulWidget {
  const _AppSwitcher({
    required this.brandLabel,
    required this.appLabels,
    required this.selectedIndex,
    required this.onSelected,
    required this.compact,
  });

  final String brandLabel;
  final List<String> appLabels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool compact;

  @override
  State<_AppSwitcher> createState() => _AppSwitcherState();
}

class _AppSwitcherState extends State<_AppSwitcher> {
  final MenuController _menuController = MenuController();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final ext = theme.extension<RuQiThemeExtension>();
    return MenuAnchor(
      controller: _menuController,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(6),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(RuQiSpacing.xs)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: colors.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        for (var i = 0; i < widget.appLabels.length; i++)
          MenuItemButton(
            key: ValueKey('console-app-option-$i'),
            onPressed: () {
              _menuController.close();
              widget.onSelected(i);
            },
            leadingIcon: SizedBox(
              width: 18,
              child: i == widget.selectedIndex
                  ? Icon(Icons.check_rounded, size: 16, color: colors.primary)
                  : null,
            ),
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size(160, 40)),
              padding: const WidgetStatePropertyAll(
                EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
              ),
              backgroundColor: WidgetStatePropertyAll(
                i == widget.selectedIndex
                    ? colors.primaryContainer
                    : Colors.transparent,
              ),
              foregroundColor: WidgetStatePropertyAll(
                i == widget.selectedIndex ? colors.primary : colors.onSurface,
              ),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            child: Text(
              widget.appLabels[i],
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: i == widget.selectedIndex
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
      ],
      builder: (context, controller, child) => Tooltip(
        message: '切换应用',
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: controller.isOpen ? controller.close : controller.open,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RuQiBrandMark(color: colors.onSurface),
                  const SizedBox(width: RuQiSpacing.xs),
                  if (!widget.compact) ...[
                    _BrandWordmark(label: widget.brandLabel),
                    const SizedBox(width: RuQiSpacing.xs),
                  ],
                  Icon(
                    Icons.swap_horiz_rounded,
                    size: 18,
                    color: ext?.inkMuted ?? colors.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ConsoleTab extends StatelessWidget {
  const _ConsoleTab({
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
      onTap: onTap,
      child: SizedBox(
        width: 80,
        height: 56,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              width: 32,
              height: 3,
              decoration: BoxDecoration(
                color: selected
                    ? theme.colorScheme.primary
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
