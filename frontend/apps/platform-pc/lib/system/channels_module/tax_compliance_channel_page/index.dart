import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class TaxComplianceChannelBody extends StatelessWidget {
  const TaxComplianceChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '税率合规渠道',
    description: '配置全球税费计算与合规校验服务。',
    info: '税率合规渠道用于维护不同国家、地区和商品类目的税率，并在交易与结算环节进行合规校验。',
    icon: Icons.receipt_long_outlined,
    providers: [
      ChannelProviderItem(
        name: 'Avalara',
        description: '全球间接税计算与合规服务。',
        endpoint: 'sandbox-rest.avatax.com',
      ),
      ChannelProviderItem(
        name: 'Vertex',
        description: '多国家税率计算和申报支持。',
        endpoint: 'api.vertexinc.com',
      ),
      ChannelProviderItem(
        name: 'EU VAT',
        description: '欧洲增值税号与税率校验。',
        endpoint: 'ec.europa.eu/taxation_customs',
      ),
      ChannelProviderItem(
        name: '自定义税率',
        description: '平台按地区维护固定税率规则。',
        endpoint: 'internal/tax-rules',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
