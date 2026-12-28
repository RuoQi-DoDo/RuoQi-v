import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

/// 打开中国大陆微信支付配置面板。
Future<void> showWechatPaySettingsDialog(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: '微信支付（中国大陆） 设置',
    child: const WechatPaySettingsForm(),
  );
}

/// 中国大陆微信支付服务商配置表单。
class WechatPaySettingsForm extends StatefulWidget {
  const WechatPaySettingsForm({super.key});

  @override
  State<WechatPaySettingsForm> createState() => _WechatPaySettingsFormState();
}

class _WechatPaySettingsFormState extends State<WechatPaySettingsForm> {
  bool _enabled = false;
  late final TextEditingController _appId;
  late final TextEditingController _mchId;
  late final TextEditingController _serialNumber;
  late final TextEditingController _apiV3Key;
  late final TextEditingController _privateKey;
  late final TextEditingController _platformCert;
  late final TextEditingController _notifyUrl;

  static const _setupSteps = [
    '第一步：使用中国大陆商户主体登录微信支付商户平台并开通对应的支付产品；',
    '第二步：在商户平台绑定 AppID 并获取商户号；',
    '第三步：申请商户 API 证书，获取证书序列号和商户私钥；',
    '第四步：设置 APIv3 密钥、平台证书和异步回调地址后启用。',
  ];

  @override
  void initState() {
    super.initState();
    _appId = TextEditingController();
    _mchId = TextEditingController();
    _serialNumber = TextEditingController();
    _apiV3Key = TextEditingController();
    _privateKey = TextEditingController();
    _platformCert = TextEditingController();
    _notifyUrl = TextEditingController();
  }

  @override
  void dispose() {
    _appId.dispose();
    _mchId.dispose();
    _serialNumber.dispose();
    _apiV3Key.dispose();
    _privateKey.dispose();
    _platformCert.dispose();
    _notifyUrl.dispose();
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
            title: const Text('启用微信支付（中国大陆）'),
            subtitle: Text(
              '启用后，中国大陆用户可通过微信支付完成充值、订阅等在线支付。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          TextField(
            controller: _appId,
            decoration: const InputDecoration(
              labelText: 'AppID*',
              helperText: '与商户号绑定的微信应用或公众号 AppID。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _mchId,
            decoration: const InputDecoration(
              labelText: '商户号*',
              helperText: '微信支付商户平台中的商户号（MchID）。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _serialNumber,
            decoration: const InputDecoration(
              labelText: '商户证书序列号*',
              helperText: '商户 API 证书的序列号。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _apiV3Key,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'APIv3密钥*',
              helperText: '用于解密微信支付回调通知，保存后仅显示脱敏结果。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _privateKey,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: '商户私钥*',
              helperText: '商户 API 证书对应的私钥内容。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _platformCert,
            decoration: const InputDecoration(
              labelText: '平台证书',
              helperText: '填写微信支付平台证书内容或服务端证书文件路径。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _notifyUrl,
            decoration: const InputDecoration(
              labelText: '异步回调地址',
              helperText: '微信支付结果通知的平台接口地址。',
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
