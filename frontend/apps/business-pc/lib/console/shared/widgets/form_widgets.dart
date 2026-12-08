// 工作区页面共用的按钮与搜索控件。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../theme/account_theme.dart';

class AccountPrimaryButton extends StatelessWidget {
  const AccountPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final style = FilledButton.styleFrom(
      backgroundColor: context.accountPrimary,
      foregroundColor: Theme.of(context).colorScheme.onPrimary,
      minimumSize: Size(compact ? 72 : 88, compact ? 32 : 36),
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      elevation: 0,
    );
    if (icon == null) {
      return FilledButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class AccountOutlineButton extends StatelessWidget {
  const AccountOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.compact = false,
    this.danger = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool compact;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = danger
        ? theme.colorScheme.error
        : theme.colorScheme.onSurface;
    final style = OutlinedButton.styleFrom(
      foregroundColor: foreground,
      minimumSize: Size(compact ? 68 : 84, compact ? 32 : 36),
      padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 16, vertical: 8),
      side: BorderSide(
        color: danger
            ? theme.colorScheme.error.withValues(alpha: 0.45)
            : theme.colorScheme.outline,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    );
    if (icon == null) {
      return OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: Text(label),
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class AccountSearch extends StatelessWidget {
  const AccountSearch({
    super.key,
    required this.hintText,
    this.controller,
    this.onChanged,
    this.width = 260,
  });

  final String hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 36,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: Theme.of(context).textTheme.bodySmall,
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(Icons.search_rounded, size: 17),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.sm,
            vertical: 8,
          ),
        ),
      ),
    );
  }
}
