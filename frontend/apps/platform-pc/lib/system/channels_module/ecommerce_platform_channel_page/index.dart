import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class EcommercePlatformChannelBody extends StatelessWidget {
  const EcommercePlatformChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '电商平台集成渠道',
    description: '同步第三方电商平台的订单、商品与库存。',
    info: '电商平台集成渠道用于连接外部销售平台，统一处理商品映射、库存同步、订单拉取和发货回传。',
    icon: Icons.storefront_outlined,
    providers: [
      ChannelProviderItem(
        name: 'Amazon',
        description: 'Amazon SP-API 商品、订单和库存同步。',
        endpoint: 'sellingpartnerapi.amazon.com',
      ),
      ChannelProviderItem(
        name: 'Shopee',
        description: 'Shopee 开放平台订单与商品同步。',
        endpoint: 'partner.shopeemobile.com',
      ),
      ChannelProviderItem(
        name: 'TikTok Shop',
        description: 'TikTok Shop 订单和履约集成。',
        endpoint: 'open-api.tiktokglobalshop.com',
      ),
      ChannelProviderItem(
        name: 'TOS',
        description: 'TOS 店铺订单与商品数据同步。',
        endpoint: 'tos.example.com/openapi',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
