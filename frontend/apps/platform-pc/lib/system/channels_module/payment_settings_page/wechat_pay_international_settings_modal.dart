import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

/// 打开微信支付国际（跨境）配置面板。
Future<void> showWechatPayInternationalSettingsDialog(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: '微信支付国际（跨境） 设置',
    child: const WechatPayInternationalSettingsForm(),
  );
}

/// 微信跨境支付配置表单。
class WechatPayInternationalSettingsForm extends StatefulWidget {
  const WechatPayInternationalSettingsForm({super.key});

  @override
  State<WechatPayInternationalSettingsForm> createState() =>
      _WechatPayInternationalSettingsFormState();
}

class _WechatPayInternationalSettingsFormState
    extends State<WechatPayInternationalSettingsForm> {
  bool _enabled = false;
  int _accessMode = 1; // 0 直连模式 / 1 机构服务商 / 2 普通服务商
  late final TextEditingController _mchId;
  late final TextEditingController _appId;
  late final TextEditingController _apiV3Key;
  late final TextEditingController _serialNumber;
  late final TextEditingController _privateKey;
  late final TextEditingController _platformCert;
  late final TextEditingController _settlementCurrency;
  late final TextEditingController _notifyUrl;

  static const _setupSteps = [
    '第一步：使用境外商户主体申请微信跨境支付商户号并绑定 AppID；',
    '第二步：根据公司注册地区选择直连、机构服务商或普通服务商模式；',
    '第三步：配置 APIv3 密钥、商户证书及微信支付平台证书；',
    '第四步：填写结算币种和异步回调地址，保存后启用支付渠道。',
  ];

  @override
  void initState() {
    super.initState();
    _mchId = TextEditingController();
    _appId = TextEditingController();
    _apiV3Key = TextEditingController();
    _serialNumber = TextEditingController();
    _privateKey = TextEditingController();
    _platformCert = TextEditingController();
    _settlementCurrency = TextEditingController();
    _notifyUrl = TextEditingController();
  }

  @override
  void dispose() {
    _mchId.dispose();
    _appId.dispose();
    _apiV3Key.dispose();
    _serialNumber.dispose();
    _privateKey.dispose();
    _platformCert.dispose();
    _settlementCurrency.dispose();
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
            title: const Text('启用微信支付国际（跨境）'),
            subtitle: Text(
              '启用后，境外商户可通过微信跨境支付受理跨境收款。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          Text(
            '接入模式',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          RadioGroup<int>(
            groupValue: _accessMode,
            onChanged: (value) {
              if (value != null) {
                setState(() => _accessMode = value);
              }
            },
            child: Column(
              children: [
                RadioListTile<int>(
                  value: 0,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('直连模式'),
                  subtitle: Text(
                    '商户直接对接微信跨境支付接口，交易资金由微信支付结算给商户。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                RadioListTile<int>(
                  value: 1,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('机构服务商'),
                  subtitle: Text(
                    '由具备收单资质的机构对接接口，并通过子商户方式服务境外商户。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                RadioListTile<int>(
                  value: 2,
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('普通服务商'),
                  subtitle: Text(
                    '服务商处理交易信息流，交易资金由微信支付直接结算给商户。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _mchId,
            decoration: const InputDecoration(
              labelText: '微信跨境支付商户号（mch_id）*',
              helperText: '微信跨境支付商户平台分配的境外商户号。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _appId,
            decoration: const InputDecoration(
              labelText: 'AppID*',
              helperText: '与境外商户号绑定的公众号或其他微信载体 AppID。',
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
            controller: _serialNumber,
            decoration: const InputDecoration(
              labelText: '商户证书序列号*',
              helperText: '境外商户 API 证书的序列号。',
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
            controller: _settlementCurrency,
            decoration: const InputDecoration(
              labelText: '结算币种*',
              helperText: '一个商户号只支持一个结算币种；多币种需配置多个商户号。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _notifyUrl,
            decoration: const InputDecoration(
              labelText: '异步回调地址',
              helperText: '微信跨境支付结果通知的平台接口地址。',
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
