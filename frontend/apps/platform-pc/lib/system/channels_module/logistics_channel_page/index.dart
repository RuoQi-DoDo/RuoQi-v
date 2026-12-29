import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class LogisticsChannelBody extends StatelessWidget {
  const LogisticsChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '物流渠道',
    description: '配置承运商、电子面单与物流轨迹查询。',
    info: '物流渠道用于连接承运商服务，支持运费查询、面单打印、揽收和轨迹同步。',
    icon: Icons.local_shipping_outlined,
    providers: [
      ChannelProviderItem(
        name: 'DHL',
        description: '国际快递、运费与轨迹服务。',
        endpoint: 'api-eu.dhl.com',
      ),
      ChannelProviderItem(
        name: 'FedEx',
        description: '国际运输、面单和物流跟踪。',
        endpoint: 'apis.fedex.com',
      ),
      ChannelProviderItem(
        name: 'UPS',
        description: '全球承运与物流轨迹服务。',
        endpoint: 'onlinetools.ups.com',
      ),
      ChannelProviderItem(
        name: '顺丰',
        description: '国内及跨境物流、电子面单服务。',
        endpoint: 'bspgw.sf-express.com',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
