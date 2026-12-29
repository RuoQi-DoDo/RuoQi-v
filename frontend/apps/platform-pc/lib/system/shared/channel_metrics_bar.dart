import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

/// 渠道卡片中的单项信息。
class RuoQiChannelMetric {
  const RuoQiChannelMetric({required this.label, required this.value});

  final String label;
  final String value;
}

/// 渠道卡片的紧凑横向信息栏。
class RuoQiChannelMetricsBar extends StatelessWidget {
  const RuoQiChannelMetricsBar({super.key, required this.metrics});

  final List<RuoQiChannelMetric> metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.xs,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          for (final (index, metric) in metrics.indexed) ...[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      metric.value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (index < metrics.length - 1)
              SizedBox(
                height: 30,
                child: VerticalDivider(
                  width: 1,
                  thickness: 1,
                  color: scheme.outlineVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
