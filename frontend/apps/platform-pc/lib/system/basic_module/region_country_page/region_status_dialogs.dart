import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'region_country_models.dart';

Future<bool?> showRegionDisableConfirm(
  BuildContext context,
  RegionCountry region,
) {
  return _showStatusConfirm(
    context,
    title: '停用 ${region.zhName} 地区？',
    message: '${region.zhName} 地区停用后，将不能被使用。',
    actionLabel: '停用',
  );
}

Future<bool?> showRegionEnableConfirm(
  BuildContext context,
  RegionCountry region,
) {
  return _showStatusConfirm(
    context,
    title: '重新激活 ${region.zhName}？',
    message: '${region.zhName} 地区启用后，将可以再次被使用。',
    actionLabel: '重新激活',
  );
}

Future<bool?> _showStatusConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String actionLabel,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.42),
    builder: (dialogContext) {
      return _StatusDialogFrame(
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              message,
              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xxl),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                style: RuQiButtonStyles.danger(dialogContext),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(actionLabel),
              ),
            ),
          ],
        ),
      );
    },
  );
}

Future<bool> showRegionActivationFlow(
  BuildContext context,
  RegionCountry region,
) async {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.42),
    builder: (_) => const _ActivationProgressDialog(),
  );
  await Future<void>.delayed(const Duration(milliseconds: 850));
  if (!context.mounted) return false;
  Navigator.of(context, rootNavigator: true).pop();
  await Future<void>.delayed(const Duration(milliseconds: 80));
  if (!context.mounted) return false;
  final success = region.translationCount >= 4;
  await showDialog<void>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.42),
    builder: (dialogContext) {
      return _StatusDialogFrame(
        title: success ? '激活成功' : '激活失败',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              success
                  ? '你当前选择激活的地区&国家名称，已通过基本语言校验。'
                  : '检测到你当前的地区&国家设置的本地语言内容有 '
                        '${4 - region.translationCount.clamp(0, 4)} 处未完成录入，'
                        '请完成录入后重新激活。',
              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: Theme.of(dialogContext).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xxl),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                style: success
                    ? RuQiButtonStyles.primary(dialogContext)
                    : RuQiButtonStyles.danger(dialogContext),
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(success ? '我知道了' : '去录入'),
              ),
            ),
          ],
        ),
      );
    },
  );
  return success;
}

class _ActivationProgressDialog extends StatelessWidget {
  const _ActivationProgressDialog();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(RuQiSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('正在进行激活检查'),
              const SizedBox(height: RuQiSpacing.xl),
              LinearProgressIndicator(minHeight: 8),
              const SizedBox(height: RuQiSpacing.md),
              const Text('请稍等待，正在校验数据...'),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusDialogFrame extends StatelessWidget {
  const _StatusDialogFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                      title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: '关闭',
                    icon: const Icon(Icons.close_rounded, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.xl),
              child,
            ],
          ),
        ),
      ),
    );
  }
}
