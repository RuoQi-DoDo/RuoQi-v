import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 收款账单（运营后台）——查看全部租户向平台支付的充值与赠送账单。
class RechargeBillsPage extends StatelessWidget {
  const RechargeBillsPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('收款账单')),
      body: RechargeBillsBody(store: store),
    );
  }
}

/// 收款账单正文（供商业运营控制台内嵌展示）。
class RechargeBillsBody extends StatelessWidget {
  const RechargeBillsBody({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '收款账单',
            description: '查看全部租户向平台支付的充值、赠送与订阅账单，支持按客户筛选与导出。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          BillingLedgerPanel(
            store: store.billingStore,
            idColumnLabel: '付款编号',
            tenantNames: store.billingStore.tenantNames,
            showTenantSelector: true,
            keyPrefix: 'platform-billing',
          ),
        ],
      ),
    );
  }
}
