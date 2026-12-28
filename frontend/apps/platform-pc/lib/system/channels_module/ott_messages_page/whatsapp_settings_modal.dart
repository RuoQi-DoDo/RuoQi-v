import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

/// 打开 WhatsApp 配置面板。
Future<void> showWhatsappSettingsDialog(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: 'WhatsApp 设置',
    child: const WhatsappSettingsForm(),
  );
}

/// Meta WhatsApp Business Platform 配置表单。
class WhatsappSettingsForm extends StatefulWidget {
  const WhatsappSettingsForm({super.key});

  @override
  State<WhatsappSettingsForm> createState() => _WhatsappSettingsFormState();
}

class _WhatsappSettingsFormState extends State<WhatsappSettingsForm> {
  bool _enabled = false;
  late final TextEditingController _accessToken;
  late final TextEditingController _phoneNumberId;
  late final TextEditingController _businessAccountId;
  late final TextEditingController _graphApiVersion;
  late final TextEditingController _webhookVerifyToken;

  static const _setupSteps = [
    '第一步：在 Meta Business 中创建应用并开通 WhatsApp Business Platform；',
    '第二步：获取 WhatsApp Business Account ID、Phone Number ID 和访问令牌；',
    '第三步：配置 Webhook 地址和验证令牌，接收消息状态回调；',
    '第四步：审核通过消息模板后，即可在验证消息中引用模板名称和语言。',
  ];

  @override
  void initState() {
    super.initState();
    _accessToken = TextEditingController();
    _phoneNumberId = TextEditingController();
    _businessAccountId = TextEditingController();
    _graphApiVersion = TextEditingController(text: 'v25.0');
    _webhookVerifyToken = TextEditingController();
  }

  @override
  void dispose() {
    _accessToken.dispose();
    _phoneNumberId.dispose();
    _businessAccountId.dispose();
    _graphApiVersion.dispose();
    _webhookVerifyToken.dispose();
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
            title: const Text('启用 WhatsApp'),
            subtitle: Text(
              '启用后，可向已授权手机号发送 Meta 审核通过的模板消息。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          TextField(
            controller: _accessToken,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Access Token*',
              helperText: 'Meta Graph API 访问令牌，仅在服务端保存。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _phoneNumberId,
            decoration: const InputDecoration(
              labelText: 'Phone Number ID*',
              helperText: '发送消息接口使用的电话号码 ID。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _businessAccountId,
            decoration: const InputDecoration(
              labelText: 'WhatsApp Business Account ID（WABA ID）*',
              helperText: '同步消息模板接口使用的商业账号 ID。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _graphApiVersion,
            decoration: const InputDecoration(
              labelText: 'Graph API 版本*',
              helperText: '例如 v25.0；升级 Meta API 时可单独调整。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _webhookVerifyToken,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Webhook 验证 Token*',
              helperText: '用于 Meta Webhook 验证，保存后仅显示脱敏结果。',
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
