import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 客户余额流水（运营后台）——跨租户查看余额增减、冻结与解冻。
class CustomerBalanceLedgerPage extends StatelessWidget {
  const CustomerBalanceLedgerPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户余额流水')),
      body: CustomerBalanceLedgerBody(store: store),
    );
  }
}

/// 客户余额流水正文（供商业运营控制台内嵌展示）。
class CustomerBalanceLedgerBody extends StatelessWidget {
  const CustomerBalanceLedgerBody({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '客户余额流水',
            description: '跨租户查询账户余额的充值、赠送、消费、开票占用、余额支付及退款变动，用于对账与业务追溯。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          BalanceLedgerPanel(
            store: store.billingStore,
            tenantNames: store.billingStore.tenantNames,
            showTenantSelector: true,
            keyPrefix: 'platform-balance-ledger',
          ),
        ],
      ),
    );
  }
}
