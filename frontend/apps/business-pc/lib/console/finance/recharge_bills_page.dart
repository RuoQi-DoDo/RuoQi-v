// 支付账单：当前租户向平台支付的充值与赠送账单。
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
            title: '支付账单',
            description: '查看已通过微信、支付宝、银行卡等实际支付渠道成功付款的充值、赠送与订阅流水；待支付和已取消记录不在此展示。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          BillingLedgerPanel(
            store: billingStore,
            tenantName: tenantName,
            statuses: const {RechargeBillStatus.success},
            idColumnLabel: '付款编号',
          ),
        ],
      ),
    );
  }
}
