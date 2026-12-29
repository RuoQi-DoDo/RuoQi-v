import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class GeocodingChannelBody extends StatelessWidget {
  const GeocodingChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '地理编码渠道',
    description: '配置地址解析、坐标转换与路线规划服务。',
    info: '地理编码渠道为仓储、运输和门店业务提供地址转坐标、逆地理编码、距离计算与路线规划能力。',
    icon: Icons.place_outlined,
    providers: [
      ChannelProviderItem(
        name: 'Google Maps Platform',
        description: '全球地址解析、地图和路线规划。',
        endpoint: 'maps.googleapis.com',
      ),
      ChannelProviderItem(
        name: 'Mapbox',
        description: '地理编码、电子围栏与路径规划。',
        endpoint: 'api.mapbox.com',
      ),
      ChannelProviderItem(
        name: '高德地图',
        description: '中国及周边地区地址和路线服务。',
        endpoint: 'restapi.amap.com',
      ),
      ChannelProviderItem(
        name: 'OpenStreetMap Nominatim',
        description: '开放地图地址解析服务。',
        endpoint: 'nominatim.openstreetmap.org',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
