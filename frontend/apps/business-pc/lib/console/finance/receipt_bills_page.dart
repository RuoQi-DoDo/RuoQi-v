// 收款账单：仅展示当前租户已成功收到的结算收款与已完成退款。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

class ReceiptBillsPage extends StatelessWidget {
  const ReceiptBillsPage({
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
            title: '收款账单',
            description: '仅展示已成功的结算收款与已完成退款，支持筛选与导出。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          SettlementBillsPanel(
            store: billingStore,
            ledgerLabel: '收款账单',
            idColumnLabel: '付款编号',
            settlementTypeLabel: '结算收款',
            successfulOnly: true,
            tenantName: tenantName,
          ),
        ],
      ),
    );
  }
}
