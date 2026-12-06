import 'package:material_ui/material_ui.dart';

import 'theme/buttons.dart';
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
    this.tabs = const [],
    this.sectionIndex = -1,
    this.onSectionSelected,
  });

  /// 控制台名称，如「管理后台」。
  final String title;

  final VoidCallback onExit;

  /// 板块 Tab 标签。
  final List<String> tabs;

  /// 当前选中 Tab 索引。
  final int sectionIndex;

  final ValueChanged<int>? onSectionSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant, width: 1),
        ),
      ),
      child: Row(
        children: [
          // 左侧整组（品牌 + 标题 + 板块 Tab）吃掉剩余宽度，标题 flex
          // 分到的空档留在组内；返回按钮是行尾的非 flex 项，始终贴右上角。
          Expanded(
            child: Row(
              children: [
                const SizedBox(width: RuQiSpacing.md),
                Icon(
                  Icons.bolt_rounded,
                  size: 26,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  'RuoQi',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Container(
                  width: 1,
                  height: 20,
                  color: theme.colorScheme.outlineVariant,
                ),
                const SizedBox(width: RuQiSpacing.sm),
                // 窄屏（移动端弹窗）里标题让位给右侧返回按钮，超长省略。
                Flexible(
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
                for (var i = 0; i < tabs.length; i++)
                  _ConsoleTab(
                    label: tabs[i],
                    selected: i == sectionIndex,
                    onTap: () => onSectionSelected?.call(i),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: RuQiSpacing.sm,
              right: RuQiSpacing.md,
            ),
            child: IconButton(
              onPressed: onExit,
              tooltip: '返回工作台',
              // 参考微信小程序的“外圆 + 中心圆点”标记。
              icon: const Icon(Icons.radio_button_checked_rounded, size: 14),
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
