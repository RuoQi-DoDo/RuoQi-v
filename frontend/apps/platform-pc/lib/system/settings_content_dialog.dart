import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

/// 管理后台左侧菜单宽度与顶部导航栏高度（与 system_settings_dialog 布局一致）。
const systemSettingsMenuWidth = 300.0;
const systemSettingsTopBarHeight = 56.0;

/// 打开与内容区同尺寸的设置面板。
///
/// 面板覆盖在内容区之上（左侧菜单与顶部导航保持可见），
/// 与运营后台的「大面板模式」一致；返回后由 [Navigator.pop] 关闭。
///
/// 展示样式：不渲染半透明遮罩与投影阴影，面板作为内容区内嵌层
/// 从右侧滑入，仅用左侧/顶部细描边与菜单、顶栏分隔。
Future<T?> showSystemSettingsPanel<T>(
  BuildContext context, {
  required String title,
  required Widget child,
}) {
  final nested = _hasSettingsPanelAncestor(context);
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: '返回',
    barrierColor: Colors.transparent,
    transitionDuration: RuQiMotion.resolve(context, RuQiMotion.normal),
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      return SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(
              CurvedAnimation(
                parent: animation,
                curve: RuQiMotion.resolveCurve(context, RuQiMotion.easeOut),
              ),
            ),
        child: child,
      );
    },
    pageBuilder: (context, animation, secondaryAnimation) {
      return Stack(
        children: [
          Positioned(
            left: systemSettingsMenuWidth,
            top: systemSettingsTopBarHeight,
            right: 0,
            bottom: 0,
            child: SettingsContentPanel(
              title: title,
              nested: nested,
              child: child,
            ),
          ),
        ],
      );
    },
  );
}

bool _hasSettingsPanelAncestor(BuildContext context) {
  var nested = false;
  context.visitAncestorElements((element) {
    if (element.widget is SettingsContentPanel) {
      nested = true;
      return false;
    }
    return true;
  });
  return nested;
}

/// 内容区尺寸的设置面板：页面标题区 + 可滚动正文。
class SettingsContentPanel extends StatelessWidget {
  const SettingsContentPanel({
    super.key,
    required this.title,
    required this.child,
    this.onClose,
    this.nested = false,
  });

  final String title;
  final Widget child;

  /// 自定义关闭行为；为空时直接 [Navigator.pop]。
  final VoidCallback? onClose;

  /// 是否由已有设置面板继续打开，用于区分一级 / 二级子视图的返回图标。
  final bool nested;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final close = onClose ?? () => Navigator.of(context).pop();
    return Material(
      color: scheme.surface,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(color: scheme.outlineVariant, width: 1),
            top: BorderSide(color: scheme.outlineVariant, width: 1),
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
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: zh(
                        theme.textTheme.headlineSmall!.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.md),
                  Tooltip(
                    message: '返回',
                    child: TextButton.icon(
                      key: ValueKey(
                        nested
                            ? 'settings-panel-back-nested'
                            : 'settings-panel-back-primary',
                      ),
                      onPressed: close,
                      style: RuQiButtonStyles.link(context),
                      icon: Icon(
                        nested
                            ? Icons.chevron_left_rounded
                            : Icons.arrow_back_rounded,
                        size: 17,
                      ),
                      label: const Text('返回'),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
