import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'region_country_models.dart';

/// 地区删除确认对话框。
Future<bool?> showRegionDeleteConfirm(
  BuildContext context,
  RegionCountry region,
) {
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
                        '删除这个地区？',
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
                  '确定删除 ${region.zhName} 吗？该地区以及子集行政区域资料将一同删除。'
                  '此操作不可逆。',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xxl),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: const Text('否'),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    FilledButton(
                      style: RuQiButtonStyles.danger(dialogContext),
                      onPressed: () => Navigator.of(dialogContext).pop(true),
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
