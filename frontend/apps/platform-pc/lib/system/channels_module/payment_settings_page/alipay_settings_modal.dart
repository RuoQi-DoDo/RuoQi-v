import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

/// 打开中国大陆支付宝配置面板。
Future<void> showChinaAlipaySettingsDialog(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: '支付宝（中国大陆） 设置',
    child: const ChinaAlipaySettingsForm(),
  );
}

/// 中国大陆支付宝支付服务商配置表单。
class ChinaAlipaySettingsForm extends StatefulWidget {
  const ChinaAlipaySettingsForm({super.key});

  @override
  State<ChinaAlipaySettingsForm> createState() =>
      _ChinaAlipaySettingsFormState();
}

class _ChinaAlipaySettingsFormState extends State<ChinaAlipaySettingsForm> {
  bool _enabled = false;
  late final TextEditingController _appId;
  late final TextEditingController _signType;
  late final TextEditingController _privateKey;
  late final TextEditingController _appPublicCert;
  late final TextEditingController _alipayPublicCert;
  late final TextEditingController _alipayRootCert;
  late final TextEditingController _notifyUrl;

  static const _setupSteps = [
    '第一步：使用中国大陆商户主体登录支付宝开放平台并创建网页/移动应用；',
    '第二步：在应用设置中配置 RSA2 密钥并上传应用公钥证书；',
    '第三步：下载支付宝公钥证书与支付宝根证书；',
    '第四步：填写 AppID、应用私钥和证书路径，保存后启用支付渠道。',
  ];

  @override
  void initState() {
    super.initState();
    _appId = TextEditingController();
    _signType = TextEditingController(text: 'RSA2');
    _privateKey = TextEditingController();
    _appPublicCert = TextEditingController();
    _alipayPublicCert = TextEditingController();
    _alipayRootCert = TextEditingController();
    _notifyUrl = TextEditingController();
  }

  @override
  void dispose() {
    _appId.dispose();
    _signType.dispose();
    _privateKey.dispose();
    _appPublicCert.dispose();
    _alipayPublicCert.dispose();
    _alipayRootCert.dispose();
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
            title: const Text('启用支付宝（中国大陆）'),
            subtitle: Text(
              '启用后，中国大陆用户可通过支付宝完成充值、订阅等在线支付。',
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
              helperText: '支付宝开放平台应用详情中的 AppID。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _signType,
            decoration: const InputDecoration(
              labelText: '签名方式',
              helperText: '推荐使用 RSA2。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _privateKey,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: '应用私钥*',
              helperText: '用于服务端签名，保存后仅显示脱敏结果。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _appPublicCert,
            decoration: const InputDecoration(
              labelText: '应用公钥证书',
              helperText: '填写证书内容或服务端证书文件路径。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _alipayPublicCert,
            decoration: const InputDecoration(
              labelText: '支付宝公钥证书',
              helperText: '用于验证支付宝异步通知与查询结果。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _alipayRootCert,
            decoration: const InputDecoration(
              labelText: '支付宝根证书',
              helperText: '填写支付宝根证书内容或服务端证书文件路径。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _notifyUrl,
            decoration: const InputDecoration(
              labelText: '异步回调地址',
              helperText: '支付宝支付结果通知的平台接口地址。',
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
