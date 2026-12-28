import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

/// 打开支付宝国际（Alipay+）配置面板。
Future<void> showAlipayInternationalSettingsDialog(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: '支付宝国际（Alipay+） 设置',
    child: const AlipayInternationalSettingsForm(),
  );
}

/// 支付宝国际（Alipay+ / Antom）配置表单。
class AlipayInternationalSettingsForm extends StatefulWidget {
  const AlipayInternationalSettingsForm({super.key});

  @override
  State<AlipayInternationalSettingsForm> createState() =>
      _AlipayInternationalSettingsFormState();
}

class _AlipayInternationalSettingsFormState
    extends State<AlipayInternationalSettingsForm> {
  bool _enabled = false;
  late final TextEditingController _clientId;
  late final TextEditingController _merchantAccountId;
  late final TextEditingController _privateKey;
  late final TextEditingController _antomPublicKey;
  late final TextEditingController _acquiringRegion;
  late final TextEditingController _settlementCurrency;
  late final TextEditingController _notifyUrl;

  static const _setupSteps = [
    '第一步：使用境外商户主体完成 Antom 入驻与 KYC 审核；',
    '第二步：在 Antom 商户后台创建应用并获取 Client ID；',
    '第三步：生成 RSA2 密钥对，上传商户公钥并保存 Antom 公钥；',
    '第四步：填写收单地区、结算币种和异步回调地址，保存后启用。',
  ];

  @override
  void initState() {
    super.initState();
    _clientId = TextEditingController();
    _merchantAccountId = TextEditingController();
    _privateKey = TextEditingController();
    _antomPublicKey = TextEditingController();
    _acquiringRegion = TextEditingController();
    _settlementCurrency = TextEditingController();
    _notifyUrl = TextEditingController();
  }

  @override
  void dispose() {
    _clientId.dispose();
    _merchantAccountId.dispose();
    _privateKey.dispose();
    _antomPublicKey.dispose();
    _acquiringRegion.dispose();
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
            title: const Text('启用支付宝国际（Alipay+）'),
            subtitle: Text(
              '启用后，境外商户可通过 Alipay+ 钱包网络受理跨境支付。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          TextField(
            controller: _clientId,
            decoration: const InputDecoration(
              labelText: 'Client ID*',
              helperText: 'Antom 商户后台分配的应用 Client ID。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _merchantAccountId,
            decoration: const InputDecoration(
              labelText: '商户账户 ID',
              helperText: '同一 Client ID 用于多个地区时填写对应商户账户 ID。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _privateKey,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: '商户私钥*',
              helperText: '用于服务端签名，保存后仅显示脱敏结果。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _antomPublicKey,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Antom 公钥*',
              helperText: '用于验证 Antom 返回结果和异步通知签名。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _acquiringRegion,
            decoration: const InputDecoration(
              labelText: '收单地区*',
              helperText: '填写商户签约的收单地区，例如 SG、HK、US。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _settlementCurrency,
            decoration: const InputDecoration(
              labelText: '结算币种*',
              helperText: '填写与商户账户签约的结算币种，例如 CNY、HKD、USD。',
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          TextField(
            controller: _notifyUrl,
            decoration: const InputDecoration(
              labelText: '异步回调地址',
              helperText: 'Antom 支付结果通知的平台接口地址。',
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
