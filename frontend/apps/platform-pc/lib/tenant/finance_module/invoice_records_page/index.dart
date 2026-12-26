import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 开票记录（运营后台）——查看全部租户的开票申请与发票，并通过按钮进入申请开票子视图。
class InvoiceRecordsPage extends StatelessWidget {
  const InvoiceRecordsPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('开票记录')),
      body: InvoiceRecordsBody(store: store),
    );
  }
}

/// 开票正文（供商业运营控制台内嵌展示）。
class InvoiceRecordsBody extends StatefulWidget {
  const InvoiceRecordsBody({
    super.key,
    required this.store,
    this.initialTab = InvoiceCenterTab.records,
  });

  final OperationsStore store;
  final InvoiceCenterTab initialTab;

  @override
  State<InvoiceRecordsBody> createState() => _InvoiceRecordsBodyState();
}

class _InvoiceRecordsBodyState extends State<InvoiceRecordsBody> {
  late bool _applying;

  @override
  void initState() {
    super.initState();
    _applying = widget.initialTab == InvoiceCenterTab.apply;
  }

  @override
  void didUpdateWidget(covariant InvoiceRecordsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab) {
      _applying = widget.initialTab == InvoiceCenterTab.apply;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_applying) return _buildApplyView(context);
    return _buildRecordsView(context);
  }

  Widget _buildApplyView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                key: const ValueKey('platform-invoice-apply-back'),
                tooltip: '返回开票',
                onPressed: () => setState(() => _applying = false),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              const Expanded(
                child: AccountPageHeader(
                  title: '申请开票',
                  description: '为指定租户按充值金额或消耗金额提交开票申请；提交后进入开票审核。',
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          InvoiceCenterPanel(
            key: const ValueKey('platform-invoice-apply-panel'),
            store: widget.store.billingStore,
            tenantNames: widget.store.billingStore.tenantNames,
            showTenantSelector: true,
            initialTab: InvoiceCenterTab.apply,
            showTabs: false,
            keyPrefix: 'platform-invoice',
            onSubmitted: () => setState(() => _applying = false),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordsView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '开票记录',
            description: '查看全部租户的开票记录，支持下载、作废与代客户申请开票；待审核申请请在开票审核处理。',
            actions: [
              AccountPrimaryButton(
                key: const ValueKey('platform-invoice-apply-open'),
                label: '申请开票',
                icon: Icons.request_quote_outlined,
                onPressed: () => setState(() => _applying = true),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          InvoiceCenterPanel(
            key: const ValueKey('platform-invoice-records-panel'),
            store: widget.store.billingStore,
            tenantNames: widget.store.billingStore.tenantNames,
            showTenantSelector: true,
            initialTab: InvoiceCenterTab.records,
            showTabs: false,
            keyPrefix: 'platform-invoice',
          ),
        ],
      ),
    );
  }
}
