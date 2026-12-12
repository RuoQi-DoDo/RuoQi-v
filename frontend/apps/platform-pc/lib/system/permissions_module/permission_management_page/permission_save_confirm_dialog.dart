import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

/// 保存权限确认对话框。
Future<bool?> showPermissionSaveConfirm(
  BuildContext context, {
  required String role,
  required int added,
  required int removed,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.42),
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return Dialog(
        insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
        backgroundColor: theme.colorScheme.surface,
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
                    Expanded(
                      child: Text(
                        '保存权限？',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      tooltip: '关闭',
                      icon: const Icon(Icons.close_rounded, size: 22),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.xl),
                Text(
                  '$role 将新增 $added 个权限，取消 $removed 个权限。',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Text(
                  '你确定要保存修改吗？',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('取消'),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    FilledButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: RuQiButtonStyles.danger(dialogContext),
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
