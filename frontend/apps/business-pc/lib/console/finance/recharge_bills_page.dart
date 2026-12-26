// 付款账单：当前租户向平台支付的充值与赠送账单。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

class RechargeBillsPage extends StatelessWidget {
  const RechargeBillsPage({
    super.key,
    required this.billingStore,
    this.tenantName = defaultBusinessTenantName,
  });

  final BillingInvoiceStore billingStore;
  final String tenantName;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '付款账单',
            description: '查看当前账户向平台支付的充值、赠送与订阅账单，支持导出。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          BillingLedgerPanel(
            store: billingStore,
            tenantName: tenantName,
            idColumnLabel: '付款编号',
          ),
        ],
      ),
    );
  }
}
