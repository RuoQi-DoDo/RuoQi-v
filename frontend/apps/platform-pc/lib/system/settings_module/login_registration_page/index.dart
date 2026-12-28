import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/channels_module/auth_login_settings_page/auth_login_settings_modal.dart';

import 'policy_switches_modal.dart';

/// 设置-登录与注册 业务正文。
///
/// 负责登录方式、注册方式和账号创建/绑定规则；具体外部连接器凭证
/// 在「渠道 → auth渠道」中配置，消息模板在「验证消息」中配置。
class LoginRegistrationBody extends StatelessWidget {
  const LoginRegistrationBody({
    super.key,
    required this.onOpenVerificationMessages,
  });

  final VoidCallback onOpenVerificationMessages;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Text(
          '登录与注册',
          style: zh(
            theme.textTheme.headlineSmall!.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: RuQiSpacing.xxs),
        Text(
          '配置平台允许的登录方式、注册方式与账号规则。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('账号规则'),
        const SizedBox(height: RuQiSpacing.sm),
        _MethodCard(
          title: '账号创建与绑定规则',
          description: '控制第三方首次登录、自动注册和已有账号绑定行为。',
          icon: Icons.verified_user_outlined,
          statusLabel: '可配置',
          metaLabel: '全局账号策略',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '账号创建与绑定规则 设置',
            switches: const [
              PolicySwitchSpec('第三方首次登录自动注册', '未匹配到本地账户时自动创建新账户。'),
              PolicySwitchSpec('未注册手机号自动创建账号', '验证码登录时自动创建新的手机号账户。'),
              PolicySwitchSpec('未注册邮箱自动创建账号', '邮箱验证码或登录链接验证通过后自动创建账户。'),
              PolicySwitchSpec(
                '允许第三方身份绑定已有账号',
                '已登录用户可将第三方身份绑定到当前平台账户。',
                initialValue: true,
              ),
              PolicySwitchSpec('注册需要邀请码', '开启后，新用户必须输入有效邀请码才能完成注册。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('登录方式'),
        const SizedBox(height: RuQiSpacing.sm),
        _MethodCard(
          title: '验证码 / 登录链接',
          description: '配置验证码登录、登录链接及有效期、重发和尝试次数。',
          icon: Icons.password_rounded,
          statusLabel: '未启用',
          metaLabel: '发送渠道与模板在验证消息配置',
          onSetting: () => showVerificationLoginSettingsDialog(
            context,
            onOpenVerificationMessages: onOpenVerificationMessages,
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '账号密码登录',
          description: '允许用户使用账号和密码完成登录。',
          icon: Icons.lock_outline_rounded,
          statusLabel: '未启用',
          metaLabel: '独立登录策略',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '账号密码登录 设置',
            switches: const [
              PolicySwitchSpec('允许账号密码登录', '启用后，已有账户可使用账号和密码登录。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '第三方授权登录',
          description: '允许用户通过 Google 或 Telegram 授权完成登录。',
          icon: Icons.hub_outlined,
          statusLabel: '未启用',
          metaLabel: 'Google / Telegram 登录可分别启用',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '第三方授权登录 设置',
            switches: const [
              PolicySwitchSpec('允许 Google 登录', '启用后，用户可通过 Google 授权登录已有账户。'),
              PolicySwitchSpec(
                '允许 Telegram 登录',
                '启用后，用户可通过 Telegram 授权登录已有账户。',
              ),
            ],
            notice:
                'Google、Telegram 授权连接器凭证在「渠道 → auth渠道」中配置；'
                '是否允许注册在「第三方授权注册」中单独启用。',
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('注册方式'),
        const SizedBox(height: RuQiSpacing.sm),
        _MethodCard(
          title: '手机号验证码注册',
          description: '允许新用户通过手机号验证码创建账户。',
          icon: Icons.sms_outlined,
          statusLabel: '未启用',
          metaLabel: '使用验证消息渠道',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '手机号验证码注册 设置',
            switches: const [
              PolicySwitchSpec('允许手机号验证码注册', '未注册手机号通过验证码确认后可创建账户。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '邮箱验证码注册',
          description: '允许新用户通过邮箱验证码或注册链接创建账户。',
          icon: Icons.mail_outline_rounded,
          statusLabel: '未启用',
          metaLabel: '使用验证消息渠道',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '邮箱验证码注册 设置',
            switches: const [
              PolicySwitchSpec('允许邮箱验证码注册', '未注册邮箱通过验证码或注册链接确认后可创建账户。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '账号密码注册',
          description: '允许新用户直接填写账号和密码创建账户。',
          icon: Icons.person_add_alt_1_outlined,
          statusLabel: '未启用',
          metaLabel: '密码注册策略',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '账号密码注册 设置',
            switches: const [
              PolicySwitchSpec('允许账号密码注册', '启用后，注册页展示账号密码注册入口。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '第三方授权注册',
          description: '允许通过 Google 或 Telegram 授权创建新账户。',
          icon: Icons.how_to_reg_outlined,
          statusLabel: '未启用',
          metaLabel: '登录与注册可分别启用',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '第三方授权注册 设置',
            switches: const [
              PolicySwitchSpec('允许 Google 授权注册', '首次使用 Google 授权时自动创建平台账户。'),
              PolicySwitchSpec(
                '允许 Telegram 授权注册',
                '首次使用 Telegram 授权时自动创建平台账户。',
              ),
            ],
            notice: '第三方连接器凭证在「渠道 → auth渠道」中配置。',
          ),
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

class _MethodCard extends StatelessWidget {
  const _MethodCard({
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
