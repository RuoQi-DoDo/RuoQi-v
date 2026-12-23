// 业务控制台顶部导航栏。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';

class BusinessTopBar extends StatelessWidget {
  const BusinessTopBar({
    super.key,
    required this.themeMode,
    this.onThemeModeChanged,
    this.accountName = 'apm001',
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode>? onThemeModeChanged;
  final String accountName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final showDataSourceSwitcher =
        RuoQiDataSourceScope.maybeOf(context)?.showSwitcher ?? false;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.lg),
      child: Row(
        children: [
          const RuQiBrandMark(size: 24),
          const SizedBox(width: RuQiSpacing.xs),
          Text(
            'RuoQi-Business',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
          const Spacer(),
          if (showDataSourceSwitcher) ...[
            const RuoQiDataSourceDevButton(),
            const SizedBox(width: RuQiSpacing.sm),
          ],
          RuQiThemeModeSwitch(
            themeMode: themeMode,
            onChanged: onThemeModeChanged,
          ),
          const SizedBox(width: RuQiSpacing.sm),
          UserMenuButton(
            key: const ValueKey('topbar-account-menu'),
            name: accountName,
            showNameOnButton: true,
            showOnlineDot: false,
            exitLabel: '退出登录',
            showShortcut: false,
            onExit: () => showAccountToast(context, '已退出登录'),
          ),
        ],
      ),
    );
  }
}
