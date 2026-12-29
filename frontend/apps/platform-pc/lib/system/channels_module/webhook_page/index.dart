import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class WebhookBody extends StatelessWidget {
  const WebhookBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: 'Webhook',
    description: '配置业务事件回调与外部系统通知。',
    info: 'Webhook 渠道负责将业务事件主动推送给外部系统，后续应支持签名校验、失败重试和投递日志。',
    icon: Icons.api_rounded,
    providers: [
      ChannelProviderItem(
        name: '订单事件 Webhook',
        description: '订单创建、支付和状态变更回调。',
        endpoint: 'event/order.*',
      ),
      ChannelProviderItem(
        name: '库存同步 Webhook',
        description: '库存占用与变更事件同步。',
        endpoint: 'event/inventory.*',
      ),
      ChannelProviderItem(
        name: '支付结果 Webhook',
        description: '支付、退款和结算结果通知。',
        endpoint: 'event/payment.*',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
