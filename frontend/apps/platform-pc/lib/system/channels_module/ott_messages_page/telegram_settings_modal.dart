import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

/// 打开 Telegram 配置面板。
Future<void> showTelegramSettingsDialog(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: 'Telegram 设置',
    child: const TelegramSettingsForm(),
  );
}

/// Telegram Bot API 配置表单。
class TelegramSettingsForm extends StatefulWidget {
  const TelegramSettingsForm({super.key});

  @override
  State<TelegramSettingsForm> createState() => _TelegramSettingsFormState();
}

class _TelegramSettingsFormState extends State<TelegramSettingsForm> {
  bool _enabled = false;
  late final TextEditingController _botToken;
  late final TextEditingController _botUsername;
  late final TextEditingController _webhookUrl;
  late final TextEditingController _webhookSecret;

  static const _setupSteps = [
    '第一步：通过 BotFather 创建机器人并获取 Bot Token；',
    '第二步：填写 Bot 用户名，配置消息发送和回调所需信息；',
    '第三步：配置 Webhook 地址和 Secret Token，接收消息与状态回调；',
    '第四步：用户需先关注 Bot 并绑定 chat_id，平台才能主动发送消息。',
  ];

  @override
  void initState() {
    super.initState();
    _botToken = TextEditingController();
    _botUsername = TextEditingController();
    _webhookUrl = TextEditingController();
    _webhookSecret = TextEditingController();
  }

  @override
  void dispose() {
    _botToken.dispose();
    _botUsername.dispose();
    _webhookUrl.dispose();
    _webhookSecret.dispose();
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
            title: const Text('启用 Telegram'),
            subtitle: Text(
              '启用后，可向已绑定 Telegram 的用户发送验证码、登录确认和通知。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          TextField(
            controller: _botToken,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Bot Token*',
              helperText: 'BotFather 分配的令牌，仅在服务端保存。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _botUsername,
            decoration: const InputDecoration(
              labelText: 'Bot 用户名*',
              helperText: '例如 @ruoqi_message_bot。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _webhookUrl,
            decoration: const InputDecoration(
              labelText: 'Webhook 地址',
              helperText: 'Telegram 推送消息和状态回调的平台接口地址。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _webhookSecret,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Webhook Secret Token',
              helperText: '用于校验 Telegram Webhook 请求，保存后仅显示脱敏结果。',
            ),
          ),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '配置说明：',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.xs),
                for (final step in _setupSteps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      step,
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
