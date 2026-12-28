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

/// 打开 auth 连接器配置面板。
Future<void> showAuthProviderSettingsDialog(
  BuildContext context, {
  required String title,
  String? enableLabel,
  String? enableDescription,
  required List<AuthProviderFieldSpec> fields,
  required String independentNotice,
  String actionLabel = '保存并启用',
}) {
  return showSystemSettingsPanel(
    context,
    title: title,
    child: _AuthProviderSettingsForm(
      enableLabel: enableLabel,
      enableDescription: enableDescription,
      fields: fields,
      independentNotice: independentNotice,
      actionLabel: actionLabel,
    ),
  );
}

Future<void> showVerificationLoginSettingsDialog(
  BuildContext context, {
  required VoidCallback onOpenVerificationMessages,
}) {
  return showSystemSettingsPanel(
    context,
    title: '验证码 / 登录链接 设置',
    child: _VerificationLoginSettingsForm(
      onOpenVerificationMessages: onOpenVerificationMessages,
    ),
  );
}

Future<void> showTelegramLoginSettingsDialog(BuildContext context) {
  return showAuthProviderSettingsDialog(
    context,
    title: 'Telegram账号登录 设置',
    fields: const [
      AuthProviderFieldSpec('机器人用户名*'),
      AuthProviderFieldSpec('允许登录域名*', helperText: '多个域名用英文逗号分隔。'),
      AuthProviderFieldSpec('授权回调地址'),
    ],
    independentNotice:
        '此配置仅用于 Telegram 身份授权，'
        '不与「设置 → OTT渠道」或 Telegram 验证码登录共享配置。',
    actionLabel: '保存配置',
  );
}

class _VerificationLoginSettingsForm extends StatefulWidget {
  const _VerificationLoginSettingsForm({
    required this.onOpenVerificationMessages,
  });

  final VoidCallback onOpenVerificationMessages;

  @override
  State<_VerificationLoginSettingsForm> createState() =>
      _VerificationLoginSettingsFormState();
}

class _VerificationLoginSettingsFormState
    extends State<_VerificationLoginSettingsForm> {
  bool _otpLoginEnabled = false;
  bool _loginLinkEnabled = false;
  late final TextEditingController _validityMinutes;
  late final TextEditingController _resendSeconds;
  late final TextEditingController _maxAttempts;

  @override
  void initState() {
    super.initState();
    _validityMinutes = TextEditingController(text: '5');
    _resendSeconds = TextEditingController(text: '60');
    _maxAttempts = TextEditingController(text: '5');
  }

  @override
  void dispose() {
    _validityMinutes.dispose();
    _resendSeconds.dispose();
    _maxAttempts.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _otpLoginEnabled,
                  onChanged: (value) =>
                      setState(() => _otpLoginEnabled = value),
                  title: const Text('启用验证码登录'),
                  subtitle: Text(
                    '允许用户通过一次性验证码完成登录或确认身份。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _loginLinkEnabled,
                  onChanged: (value) =>
                      setState(() => _loginLinkEnabled = value),
                  title: const Text('启用登录链接'),
                  subtitle: Text(
                    '允许用户点击一次性链接完成登录。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextField(
                  controller: _validityMinutes,
                  decoration: const InputDecoration(
                    labelText: '验证码有效期（分钟）',
                    helperText: '验证码或登录链接超过有效期后自动失效。',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextField(
                  controller: _resendSeconds,
                  decoration: const InputDecoration(
                    labelText: '重发间隔（秒）',
                    helperText: '同一用户再次发送验证码前的最小等待时间。',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                TextField(
                  controller: _maxAttempts,
                  decoration: const InputDecoration(
                    labelText: '最大验证次数',
                    helperText: '超过次数后当前验证码失效，需要重新发送。',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Container(
                  padding: const EdgeInsets.all(RuQiSpacing.md),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Text(
                    '发送渠道、消息模板和短信服务商优先级由'
                    '「设置 → 验证消息 → 验证码登录」统一维护；'
                    '短信、电子邮件、OTT 服务商凭证在「渠道」页面配置。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenVerificationMessages();
                    },
                    icon: const Icon(Icons.tune_rounded, size: 17),
                    label: const Text('前往验证消息配置'),
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RuQiSpacing.lg,
            RuQiSpacing.sm,
            RuQiSpacing.lg,
            RuQiSpacing.md,
          ),
          child: Row(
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
                child: const Text('保存修改'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AuthProviderSettingsForm extends StatefulWidget {
  const _AuthProviderSettingsForm({
    required this.enableLabel,
    required this.enableDescription,
    required this.fields,
    required this.independentNotice,
    required this.actionLabel,
  });

  final String? enableLabel;
  final String? enableDescription;
  final List<AuthProviderFieldSpec> fields;
  final String independentNotice;
  final String actionLabel;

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
          if (widget.enableLabel != null && widget.enableDescription != null)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
              title: Text(widget.enableLabel!),
              subtitle: Text(
                widget.enableDescription!,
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
                child: Text(widget.actionLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
