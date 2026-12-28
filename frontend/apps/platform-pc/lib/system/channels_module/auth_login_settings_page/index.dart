import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'auth_login_settings_modal.dart';
import 'google_login_settings_modal.dart';

/// 设置-auth渠道 业务正文（替换静态原型复刻页）。
///
/// 每种登录方式独立启用、独立配置；即使与短信渠道、OTT渠道、支付渠道使用同一家
/// 渠道商，也不共享配置，避免互相覆盖。
class AuthLoginBody extends StatelessWidget {
  const AuthLoginBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Text(
          'auth渠道',
          style: zh(
            theme.textTheme.headlineSmall!.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: RuQiSpacing.xxs),
        Text(
          '按登录方式独立启用和配置，不影响其他设置页面。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('消息验证码登录'),
        const SizedBox(height: RuQiSpacing.sm),
        _LoginCard(
          title: '短信验证码登录',
          description: '独立配置短信服务商、签名和验证码模板。',
          icon: Icons.sms_outlined,
          statusLabel: '未启用',
          metaLabel: '独立配置 · 不影响短信渠道',
          onSetting: () => showSmsLoginSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _LoginCard(
          title: '电子邮件登录',
          description: '独立配置 SMTP、发件地址及登录验证邮件。',
          icon: Icons.mail_outline_rounded,
          statusLabel: '未启用',
          metaLabel: '独立配置 · 不影响电子邮件设置',
          onSetting: () => showEmailLoginSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _LoginCard(
          title: 'WhatsApp验证码登录',
          description: '独立配置 WhatsApp 业务凭证及验证码模板。',
          icon: Icons.chat_outlined,
          statusLabel: '未启用',
          metaLabel: '独立配置 · 不影响 OTT渠道',
          onSetting: () => showWhatsappLoginSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _LoginCard(
          title: 'Telegram验证码登录',
          description: '独立配置 Telegram Bot 并发送登录验证码。',
          icon: Icons.send_outlined,
          statusLabel: '未启用',
          metaLabel: '独立配置 · 不影响 OTT渠道',
          onSetting: () => showTelegramCodeLoginSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('第三方授权登录'),
        const SizedBox(height: RuQiSpacing.sm),
        _LoginCard(
          title: 'Google账号登录',
          description: '允许拥有现有商业运营账户的用户使用匹配邮箱的 Google 账户登录。',
          icon: Icons.g_mobiledata,
          statusLabel: '未启用',
          metaLabel: 'OAuth 2.0 授权',
          onSetting: () => showGoogleLoginSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _LoginCard(
          title: 'Telegram账号登录',
          description: '通过 Telegram 授权确认用户身份，并绑定到已有平台账户。',
          icon: Icons.send_outlined,
          statusLabel: '未启用',
          metaLabel: '独立授权配置',
          onSetting: () => showTelegramLoginSettingsDialog(context),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.statusLabel,
    required this.metaLabel,
    required this.onSetting,
  });

  final String title;
  final String description;
  final IconData icon;
  final String statusLabel;
  final String metaLabel;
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
                        metaLabel,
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
