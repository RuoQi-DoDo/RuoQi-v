import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

/// 渠道服务商原型项。
class ChannelProviderItem {
  const ChannelProviderItem({
    required this.name,
    required this.description,
    required this.endpoint,
  });

  final String name;
  final String description;
  final String endpoint;
}

/// 通用集成渠道页面配置。
class IntegrationChannelConfig {
  const IntegrationChannelConfig({
    required this.title,
    required this.description,
    required this.info,
    required this.icon,
    required this.providers,
  });

  final String title;
  final String description;
  final String info;
  final IconData icon;
  final List<ChannelProviderItem> providers;
}

/// 各扩展渠道共用的原型正文。
class IntegrationChannelBody extends StatelessWidget {
  const IntegrationChannelBody({super.key, required this.config});

  final IntegrationChannelConfig config;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ext = theme.extension<RuQiThemeExtension>();
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        UserPageHeader(title: config.title, description: config.description),
        const SizedBox(height: RuQiSpacing.md),
        Container(
          padding: const EdgeInsets.all(RuQiSpacing.md),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                size: 18,
                color: ext?.info ?? scheme.primary,
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Text(
                  config.info,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        Row(
          children: [
            Text(
              '支持的服务商',
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            Text(
              '共 ${config.providers.length} 个',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        IntegrationProviderGrid(icon: config.icon, providers: config.providers),
      ],
    );
  }
}

/// 可复用的渠道服务商卡片网格。
class IntegrationProviderGrid extends StatelessWidget {
  const IntegrationProviderGrid({
    super.key,
    required this.icon,
    required this.providers,
    this.onSetting,
  });

  final IconData icon;
  final List<ChannelProviderItem> providers;
  final VoidCallback? Function(ChannelProviderItem provider)? onSetting;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: RuQiSpacing.md,
      runSpacing: RuQiSpacing.md,
      children: [
        for (final provider in providers)
          _ProviderCard(
            icon: icon,
            provider: provider,
            onSetting: onSetting?.call(provider),
          ),
      ],
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.icon,
    required this.provider,
    required this.onSetting,
  });

  final IconData icon;
  final ChannelProviderItem provider;
  final VoidCallback? onSetting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SizedBox(
      width: 300,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(RuQiSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 19, color: scheme.onSurfaceVariant),
                  ),
                  const SizedBox(width: RuQiSpacing.sm),
                  Expanded(
                    child: Text(
                      provider.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: RuQiSpacing.xs),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '待配置',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  if (onSetting != null)
                    TextButton(
                      key: ValueKey(
                        'integration-provider-configure-${provider.name}',
                      ),
                      style: RuQiButtonStyles.link(context),
                      onPressed: onSetting,
                      child: const Text('配置'),
                    ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              Text(
                provider.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Row(
                children: [
                  Icon(
                    Icons.link_rounded,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      provider.endpoint,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
