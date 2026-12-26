import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 付款账单（运营后台）——查看平台向全部租户支付的结算与退款流水。
class PayoutBillsPage extends StatelessWidget {
  const PayoutBillsPage({
    super.key,
    required this.store,
    this.initialApply = false,
  });

  final OperationsStore store;
  final bool initialApply;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('付款账单')),
      body: PayoutBillsBody(store: store, initialApply: initialApply),
    );
  }
}

/// 付款账单正文（供商业运营控制台内嵌展示）。
class PayoutBillsBody extends StatefulWidget {
  const PayoutBillsBody({
    super.key,
    required this.store,
    this.initialApply = false,
  });

  final OperationsStore store;
  final bool initialApply;

  @override
  State<PayoutBillsBody> createState() => _PayoutBillsBodyState();
}

class _PayoutBillsBodyState extends State<PayoutBillsBody> {
  late bool _applying;

  @override
  void initState() {
    super.initState();
    _applying = widget.initialApply;
  }

  @override
  void didUpdateWidget(covariant PayoutBillsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialApply != widget.initialApply) {
      _applying = widget.initialApply;
    }
  }

  @override
  Widget build(BuildContext context) {
    return _applying ? _buildApplyView() : _buildRecordsView();
  }

  Widget _buildApplyView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                key: const ValueKey('platform-payout-refund-apply-back'),
                tooltip: '返回付款账单',
                onPressed: () => setState(() => _applying = false),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              const Expanded(
                child: AccountPageHeader(
                  title: '申请退款',
                  description: '为指定租户按当前可退余额提交退款申请，审核进度可在付款账单中查看。',
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          RefundCenterPanel(
            store: widget.store.billingStore,
            tenantNames: widget.store.billingStore.tenantNames,
            showTenantSelector: true,
            initialTab: RefundCenterTab.apply,
            showTabs: false,
            keyPrefix: 'platform-refund',
            onSubmitted: () => setState(() => _applying = false),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '付款账单',
            description: '查看平台向全部租户支付的结算与退款流水，支持按客户筛选与导出。',
            actions: [
              AccountPrimaryButton(
                key: const ValueKey('platform-payout-refund-apply-open'),
                label: '申请退款',
                icon: Icons.currency_exchange_rounded,
                onPressed: () => setState(() => _applying = true),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          SettlementBillsPanel(
            store: widget.store.billingStore,
            ledgerLabel: '付款账单',
            idColumnLabel: '付款编号',
            settlementTypeLabel: '结算付款',
            tenantNames: widget.store.billingStore.tenantNames,
            showTenantSelector: true,
            keyPrefix: 'platform-payout-billing',
          ),
        ],
      ),
    );
  }
}
