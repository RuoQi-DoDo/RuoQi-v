import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

/// 可在业务原型弹窗内切换的应用定义。
class PrototypeApp {
  const PrototypeApp({
    required this.label,
    required this.title,
    required this.builder,
  });

  final String label;
  final String title;
  final Widget Function() builder;
}

/// 业务原型的统一弹窗壳：控制台顶栏（品牌 + 应用切换 + 返回）+ 原型内容。
///
/// 与平台端「系统管理 / 运营后台」弹窗保持一致：铺满窗口、`surface` 背景、
/// 顶栏提供标题、应用切换与返回；正文区承载原型页面，原型自带的 AppBar 由
/// `embedded: true` 隐藏，避免出现两条顶栏。
class PrototypeDialog {
  const PrototypeDialog._();

  static Future<void> show(
    BuildContext context, {
    required List<PrototypeApp> apps,
    required int initialIndex,
  }) {
    assert(apps.isNotEmpty);
    assert(initialIndex >= 0 && initialIndex < apps.length);
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) =>
          _PrototypeDialogView(apps: apps, initialIndex: initialIndex),
    );
  }
}

class _PrototypeDialogView extends StatefulWidget {
  const _PrototypeDialogView({required this.apps, required this.initialIndex});

  final List<PrototypeApp> apps;
  final int initialIndex;

  @override
  State<_PrototypeDialogView> createState() => _PrototypeDialogViewState();
}

class _PrototypeDialogViewState extends State<_PrototypeDialogView> {
  late int _index;

  PrototypeApp get _app => widget.apps[_index];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final canSwitch = widget.apps.length > 1;
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: _app.title,
            appLabels: [for (final app in widget.apps) app.label],
            selectedAppIndex: _index,
            onAppSelected: canSwitch ? _selectApp : null,
            onExit: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: KeyedSubtree(
              key: ValueKey(_app.title),
              child: _app.builder(),
            ),
          ),
        ],
      ),
    );
  }

  void _selectApp(int index) {
    setState(() => _index = index);
  }
}
