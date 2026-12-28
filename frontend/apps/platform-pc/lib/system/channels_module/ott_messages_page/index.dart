import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'telegram_settings_modal.dart';
import 'whatsapp_settings_modal.dart';

/// 设置-OTT渠道 业务正文。
///
/// WhatsApp、Telegram 等即时通讯渠道独立配置，
/// 不与短信渠道、电子邮件或 auth渠道配置共享状态。
class OttMessagesBody extends StatelessWidget {
  const OttMessagesBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Text(
          'OTT渠道',
          style: zh(
            theme.textTheme.headlineSmall!.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: RuQiSpacing.xxs),
        Text(
          '配置 WhatsApp、Telegram 等即时通讯渠道。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _ProviderCard(
          title: 'WhatsApp',
          description:
              '通过 Meta WhatsApp Business Platform 发送审核通过的模板消息，'
              '支持多语言、正文变量和按钮参数。',
          icon: Icons.chat_outlined,
          statusLabel: '未配置',
          verificationLabel: '最近验证：尚未验证',
          onSetting: () => showWhatsappSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _ProviderCard(
          title: 'Telegram',
          description: '通过 Telegram Bot API 向已绑定用户发送验证码、登录确认和通知。',
          icon: Icons.send_outlined,
          statusLabel: '未配置',
          verificationLabel: '最近验证：尚未验证',
          onSetting: () => showTelegramSettingsDialog(context),
        ),
      ],
    );
  }
}

class _ProviderCard extends StatelessWidget {
  const _ProviderCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.statusLabel,
    required this.verificationLabel,
    required this.onSetting,
  });

  final String title;
  final String description;
  final IconData icon;
  final String statusLabel;
  final String verificationLabel;
  final VoidCallback onSetting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 22, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: RuQiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: RuQiSpacing.sm,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          statusLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        verificationLabel,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            TextButton(
              onPressed: onSetting,
              style: RuQiButtonStyles.link(context),
              child: const Text('设置'),
            ),
          ],
        ),
      ),
    );
  }
}
