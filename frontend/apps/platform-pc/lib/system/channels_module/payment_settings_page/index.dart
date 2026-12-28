import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'alipay_international_settings_modal.dart';
import 'alipay_settings_modal.dart';
import 'wechat_pay_international_settings_modal.dart';
import 'wechat_pay_settings_modal.dart';

/// 设置-支付渠道 业务正文。
///
/// 中国大陆及跨境支付宝、微信支付渠道分别提供独立的「设置」入口。
class PaymentSettingsBody extends StatelessWidget {
  const PaymentSettingsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Text(
          '支付渠道',
          style: zh(
            theme.textTheme.headlineSmall!.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: RuQiSpacing.xxs),
        Text(
          '配置支付服务商与收款渠道。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _ProviderCard(
          title: '支付宝（中国大陆）',
          description:
              '支付宝为商户提供安全便捷的在线支付能力，'
              '支持电脑网站支付、手机网站支付、扫码支付等常用收款场景。',
          icon: Icons.account_balance_wallet_outlined,
          statusLabel: '未配置',
          verificationLabel: '最近验证：尚未验证',
          onSetting: () => showChinaAlipaySettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _ProviderCard(
          title: '微信支付（中国大陆）',
          description:
              '微信支付为商户提供多种支付方式，'
              '支持扫码支付、JSAPI 支付、小程序支付及 APP 支付等场景。',
          icon: Icons.chat_bubble_outline_rounded,
          statusLabel: '未配置',
          verificationLabel: '最近验证：尚未验证',
          onSetting: () => showWechatPaySettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _ProviderCard(
          title: '支付宝国际（Alipay+）',
          description:
              '面向境外商户与跨境收款场景，通过 Antom 接入 Alipay+ 钱包网络，'
              '支持多地区和多币种结算。',
          icon: Icons.public_rounded,
          statusLabel: '未配置',
          verificationLabel: '最近验证：尚未验证',
          onSetting: () => showAlipayInternationalSettingsDialog(context),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _ProviderCard(
          title: '微信支付国际（跨境）',
          description:
              '面向境外商户与跨境收款场景，支持直连、机构服务商等接入模式，'
              '并使用独立的境外商户号和结算币种配置。',
          icon: Icons.language_rounded,
          statusLabel: '未配置',
          verificationLabel: '最近验证：尚未验证',
          onSetting: () => showWechatPayInternationalSettingsDialog(context),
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
