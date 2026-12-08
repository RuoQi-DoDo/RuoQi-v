// 工作区共用颜色与当前主题色辅助方法。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

const accountGreen = Color(0xFF16A34A);
const accountOrange = Color(0xFFD97706);
const accountRed = Color(0xFFDC2626);

extension AccountThemeColors on BuildContext {
  Color get accountPrimary => Theme.of(this).colorScheme.primary;
}

Color accountMuted(BuildContext context) {
  final theme = Theme.of(context);
  return theme.extension<RuQiThemeExtension>()?.inkMuted ??
      theme.colorScheme.onSurfaceVariant;
}

Color accountPanelColor(BuildContext context) {
  final theme = Theme.of(context);
  return theme.brightness == Brightness.dark
      ? theme.colorScheme.surfaceContainerLow
      : theme.colorScheme.surfaceContainerLowest;
}
