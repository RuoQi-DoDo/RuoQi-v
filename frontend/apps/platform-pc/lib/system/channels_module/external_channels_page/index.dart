import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

/// 设置-其他渠道 业务正文。
///
/// 仅用于配置未归属到短信渠道、电子邮件、OTT渠道、支付渠道和 auth渠道
/// 的第三方平台。已有独立配置页面的渠道不在此重复展示。
class ExternalChannelsBody extends StatelessWidget {
  const ExternalChannelsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        const UserPageHeader(
          title: '其他渠道',
          description: '配置未归属到短信、邮件、OTT、支付和登录页面的第三方平台。',
        ),
        const SizedBox(height: RuQiSpacing.lg),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: RuQiSpacing.lg,
              vertical: 72,
            ),
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.hub_outlined,
                    size: 26,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Text(
                  '暂无其他渠道',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xs),
                Text(
                  '短信、电子邮件、OTT、支付和登录相关渠道请前往各自配置页面。',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
