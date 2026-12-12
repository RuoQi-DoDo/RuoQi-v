import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'menu_models.dart';

/// 菜单删除确认对话框。
Future<bool?> showMenuDeleteConfirm(BuildContext context, MenuItem item) {
  return showDialog<bool>(
    context: context,
    builder: (context) {
      return Dialog(
        insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
        backgroundColor: Theme.of(context).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.xl,
              RuQiSpacing.lg,
              RuQiSpacing.xl,
              RuQiSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(child: SizedBox()),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      tooltip: '关闭',
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                Text(
                  '删除这个菜单？',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xl),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: [
                    Text(
                      '确定删除吗？该菜单以及「${item.name}」子菜单资料将一同删除。此操作不可逆。',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('否'),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    FilledButton(
                      style: RuQiButtonStyles.danger(context),
                      onPressed: () => Navigator.of(context).pop(true),
                      child: const Text('是'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
