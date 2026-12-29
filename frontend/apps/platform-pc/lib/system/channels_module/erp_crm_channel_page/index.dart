import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class ErpCrmChannelBody extends StatelessWidget {
  const ErpCrmChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: 'ERP/CRM系统渠道',
    description: '同步企业资源计划和客户关系管理系统。',
    info: 'ERP/CRM 渠道用于连接企业核心系统，同步客户、供应商、商品、库存、财务和业务单据。',
    icon: Icons.business_center_outlined,
    providers: [
      ChannelProviderItem(
        name: 'SAP',
        description: '企业资源计划和主数据集成。',
        endpoint: 'sap.example.com/odata',
      ),
      ChannelProviderItem(
        name: 'NetSuite',
        description: '财务、订单和库存数据同步。',
        endpoint: 'rest.netsuite.com',
      ),
      ChannelProviderItem(
        name: 'Salesforce',
        description: '客户、商机和工单数据同步。',
        endpoint: 'login.salesforce.com',
      ),
      ChannelProviderItem(
        name: 'Odoo',
        description: 'ERP、CRM 与库存模块集成。',
        endpoint: 'odoo.example.com/jsonrpc',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
