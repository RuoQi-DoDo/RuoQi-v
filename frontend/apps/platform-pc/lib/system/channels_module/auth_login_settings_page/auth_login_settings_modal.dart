import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

class AuthProviderFieldSpec {
  const AuthProviderFieldSpec(
    this.label, {
    this.helperText,
    this.initialValue = '',
    this.obscureText = false,
  });

  final String label;
  final String? helperText;
  final String initialValue;
  final bool obscureText;
}

/// 打开 auth 登录方式的独立配置面板。
Future<void> showAuthProviderSettingsDialog(
  BuildContext context, {
  required String title,
  required String enableLabel,
  required String enableDescription,
  required List<AuthProviderFieldSpec> fields,
  required String independentNotice,
}) {
  return showSystemSettingsPanel(
    context,
    title: title,
    child: _AuthProviderSettingsForm(
      enableLabel: enableLabel,
      enableDescription: enableDescription,
      fields: fields,
      independentNotice: independentNotice,
    ),
  );
}

Future<void> showSmsLoginSettingsDialog(BuildContext context) {
  return showAuthProviderSettingsDialog(
    context,
    title: '短信验证码登录 设置',
    enableLabel: '启用短信验证码登录',
    enableDescription: '启用后，用户可通过短信验证码完成登录。',
    fields: const [
      AuthProviderFieldSpec('AccessKeyID*'),
      AuthProviderFieldSpec('AccessKeySecret*', obscureText: true),
      AuthProviderFieldSpec('短信签名*'),
      AuthProviderFieldSpec('验证码模板 ID*'),
    ],
    independentNotice: '此配置仅用于 auth 登录，不与「设置 → 短信渠道」共享或互相覆盖。',
  );
}

Future<void> showEmailLoginSettingsDialog(BuildContext context) {
  return showAuthProviderSettingsDialog(
    context,
    title: '电子邮件登录 设置',
    enableLabel: '启用电子邮件登录',
    enableDescription: '启用后，用户可通过电子邮件验证码或登录链接登录。',
    fields: const [
      AuthProviderFieldSpec('SMTP地址*', initialValue: 'smtp.yourservice.com'),
      AuthProviderFieldSpec('SMTP端口*', initialValue: '587'),
      AuthProviderFieldSpec('SMTP用户名*'),
      AuthProviderFieldSpec('SMTP密码*', obscureText: true),
      AuthProviderFieldSpec('发件地址*'),
    ],
    independentNotice: '此配置仅用于 auth 登录，不与「设置 → 电子邮件」共享或互相覆盖。',
  );
}

Future<void> showWhatsappLoginSettingsDialog(BuildContext context) {
  return showAuthProviderSettingsDialog(
    context,
    title: 'WhatsApp验证码登录 设置',
    enableLabel: '启用 WhatsApp 验证码登录',
    enableDescription: '启用后，用户可通过 WhatsApp 模板验证码登录。',
    fields: const [
      AuthProviderFieldSpec('Access Token*', obscureText: true),
      AuthProviderFieldSpec('Phone Number ID*'),
      AuthProviderFieldSpec('模板名称*'),
      AuthProviderFieldSpec('语言代码*', initialValue: 'en'),
    ],
    independentNotice: '此配置仅用于 auth 登录，不与「设置 → OTT渠道」共享或互相覆盖。',
  );
}

Future<void> showTelegramCodeLoginSettingsDialog(BuildContext context) {
  return showAuthProviderSettingsDialog(
    context,
    title: 'Telegram验证码登录 设置',
    enableLabel: '启用 Telegram 验证码登录',
    enableDescription: '启用后，用户可通过 Telegram Bot 消息验证码登录。',
    fields: const [
      AuthProviderFieldSpec('Bot Token*', obscureText: true),
      AuthProviderFieldSpec('Bot 用户名*'),
      AuthProviderFieldSpec('Webhook 地址'),
    ],
    independentNotice: '此配置仅用于 auth 登录，不与「设置 → OTT渠道」共享或互相覆盖。',
  );
}

Future<void> showTelegramLoginSettingsDialog(BuildContext context) {
  return showAuthProviderSettingsDialog(
    context,
    title: 'Telegram账号登录 设置',
    enableLabel: '启用 Telegram 授权登录',
    enableDescription: '启用后，用户可通过 Telegram 授权登录并绑定已有账户。',
    fields: const [
      AuthProviderFieldSpec('机器人用户名*'),
      AuthProviderFieldSpec('允许登录域名*', helperText: '多个域名用英文逗号分隔。'),
      AuthProviderFieldSpec('授权回调地址'),
    ],
    independentNotice:
        '此配置仅用于 Telegram 身份授权，'
        '不与「设置 → OTT渠道」或 Telegram 验证码登录共享配置。',
  );
}

class _AuthProviderSettingsForm extends StatefulWidget {
  const _AuthProviderSettingsForm({
    required this.enableLabel,
    required this.enableDescription,
    required this.fields,
    required this.independentNotice,
  });

  final String enableLabel;
  final String enableDescription;
  final List<AuthProviderFieldSpec> fields;
  final String independentNotice;

  @override
  State<_AuthProviderSettingsForm> createState() =>
      _AuthProviderSettingsFormState();
}

class _AuthProviderSettingsFormState extends State<_AuthProviderSettingsForm> {
  bool _enabled = false;
  late final List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = [
      for (final field in widget.fields)
        TextEditingController(text: field.initialValue),
    ];
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
            title: Text(widget.enableLabel),
            subtitle: Text(
              widget.enableDescription,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          for (var i = 0; i < widget.fields.length; i++) ...[
            TextField(
              controller: _controllers[i],
              obscureText: widget.fields[i].obscureText,
              decoration: InputDecoration(
                labelText: widget.fields[i].label,
                helperText: widget.fields[i].helperText,
              ),
            ),
            if (i < widget.fields.length - 1)
              const SizedBox(height: RuQiSpacing.md),
          ],
          const SizedBox(height: RuQiSpacing.md),
          Container(
            padding: const EdgeInsets.all(RuQiSpacing.md),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: theme.colorScheme.outlineVariant,
                width: 1,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Expanded(
                  child: Text(
                    widget.independentNotice,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.tertiary(context),
                child: const Text('取消'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.primary(context),
                child: const Text('保存并启用'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
