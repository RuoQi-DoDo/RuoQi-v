import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class PayoutChannelBody extends StatelessWidget {
  const PayoutChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '付款渠道',
    description: '配置供应商付款、佣金提现与结算打款渠道。',
    info: '付款渠道处理资金出款，与面向客户的收款类支付渠道分开管理，便于独立控制权限、额度和对账。',
    icon: Icons.account_balance_wallet_outlined,
    providers: [
      ChannelProviderItem(
        name: '银行转账',
        description: '企业网银或银企直连付款。',
        endpoint: 'bank-transfer',
      ),
      ChannelProviderItem(
        name: 'Stripe Payouts',
        description: '跨境账户余额提现与批量打款。',
        endpoint: 'api.stripe.com/v1/payouts',
      ),
      ChannelProviderItem(
        name: 'Wise',
        description: '多币种跨境付款与结算。',
        endpoint: 'api.transferwise.com',
      ),
      ChannelProviderItem(
        name: '支付宝转账',
        description: '人民币佣金与供应商付款。',
        endpoint: 'openapi.alipay.com',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
