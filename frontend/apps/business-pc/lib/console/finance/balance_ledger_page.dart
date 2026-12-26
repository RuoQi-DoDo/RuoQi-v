// 余额流水：逐笔查看当前租户账户余额的增减、冻结与解冻。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

class BalanceLedgerPage extends StatelessWidget {
  const BalanceLedgerPage({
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
            title: '余额流水',
            description: '逐笔查看账户余额的充值、赠送、消费、开票占用、余额支付及退款变动，支持按方向、业务类型和关联单号追溯。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          BalanceLedgerPanel(
            store: billingStore,
            tenantName: tenantName,
            keyPrefix: 'business-balance-ledger',
          ),
        ],
      ),
    );
  }
}
