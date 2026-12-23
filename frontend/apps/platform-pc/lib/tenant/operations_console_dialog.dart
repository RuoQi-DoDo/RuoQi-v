// 运营后台入口弹窗（手写，勿被 rp2flutter 生成逻辑覆盖）。
//
// 交互方式与 管理后台（系统管理）一致：点击左侧菜单项后，
// 在弹窗右侧内容区直接打开对应的真实业务页，不再 push 完整页面路由。
// 弹窗顶部为按规范 §6.7 实现的控制台导航栏（品牌 + 退出）；
// 菜单导航全部在左侧树形菜单中（板块 → 页面），来源为真实业务页。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../bootstrap/data_source.dart';
import 'operations_nav.dart';
import 'operations_sidebar.dart';

const tenantConsoleRouteId = 'tenant';

/// 运营后台（租户管理后台）入口弹窗。
class OperationsConsoleDialog {
  static Future<void> show(
    BuildContext context, {
    List<String> appLabels = const [],
    int selectedAppIndex = -1,
    ValueChanged<int>? onAppSelected,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => _OperationsConsoleDialog(
        appLabels: appLabels,
        selectedAppIndex: selectedAppIndex,
        onAppSelected: onAppSelected,
      ),
    );
  }
}

OperationsNavItem? operationsNavItemById(String? id) {
  for (final section in operationsNavSections) {
    for (final item in section.items) {
      if (item.id == id) return item;
    }
  }
  return null;
}

/// URL 路由模式下的租户运营控制台。
class OperationsConsoleRoutePage extends StatelessWidget {
  const OperationsConsoleRoutePage({
    super.key,
    required this.selectedId,
    required this.onItemSelected,
    required this.onAppSelected,
    required this.onExit,
    this.appLabels = const [],
    this.selectedAppIndex = -1,
  });

  final String selectedId;
  final ValueChanged<String> onItemSelected;
  final ValueChanged<int>? onAppSelected;
  final VoidCallback onExit;
  final List<String> appLabels;
  final int selectedAppIndex;

  @override
  Widget build(BuildContext context) {
    final selected =
        operationsNavItemById(selectedId) ??
        operationsNavSections.first.items.first;
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: '租户运营',
            brandLabel: 'RuoQi-Platform',
            onExit: onExit,
            appLabels: appLabels,
            selectedAppIndex: selectedAppIndex,
            onAppSelected: onAppSelected,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OperationsSidebar(
                  selectedId: selected.label,
                  onSelected: (item) => onItemSelected(item.id),
                ),
                Expanded(
                  child: RuoQiDataSourceGate(
                    domainId: PlatformDataDomain.operations.id,
                    child: ConsoleContentTheme(
                      child: ColoredBox(
                        key: ValueKey(selected.id),
                        color: Theme.of(context).colorScheme.surface,
                        child: selected.builder(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationsConsoleDialog extends StatefulWidget {
  const _OperationsConsoleDialog({
    this.appLabels = const [],
    this.selectedAppIndex = -1,
    this.onAppSelected,
  });

  final List<String> appLabels;
  final int selectedAppIndex;
  final ValueChanged<int>? onAppSelected;

  @override
  State<_OperationsConsoleDialog> createState() =>
      _OperationsConsoleDialogState();
}

class _OperationsConsoleDialogState extends State<_OperationsConsoleDialog> {
  OperationsNavItem? _selected;

  @override
  void initState() {
    super.initState();
    // 默认打开第一个板块的第一个菜单项，与 管理后台 一致。
    final first = operationsNavSections.first;
    _selected = first.items.isEmpty ? null : first.items.first;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          // 顶部导航栏：品牌 + 退出
          ConsoleTopBar(
            title: '租户运营',
            brandLabel: 'RuoQi-Platform',
            onExit: () => Navigator.of(context).pop(),
            appLabels: widget.appLabels,
            selectedAppIndex: widget.selectedAppIndex,
            onAppSelected: widget.onAppSelected,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 左侧菜单
                OperationsSidebar(
                  selectedId: selected?.label,
                  onSelected: (item) => setState(() => _selected = item),
                ),
                // 右侧内容区：展示选中菜单项对应的真实业务页
                Expanded(
                  child: RuoQiDataSourceGate(
                    domainId: PlatformDataDomain.operations.id,
                    child: ConsoleContentTheme(
                      child: selected == null
                          ? ColoredBox(
                              color: Theme.of(context).colorScheme.surface,
                            )
                          : ColoredBox(
                              key: ValueKey(selected.label),
                              color: Theme.of(context).colorScheme.surface,
                              child: selected.builder(context),
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
