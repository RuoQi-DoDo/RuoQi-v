// 开票记录：当前租户的开票记录，通过页内按钮进入申请开票子视图。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

class InvoiceRecordsPage extends StatefulWidget {
  const InvoiceRecordsPage({
    super.key,
    required this.billingStore,
    this.tenantName = defaultBusinessTenantName,
    this.initialTab = InvoiceCenterTab.records,
  });

  final BillingInvoiceStore billingStore;
  final String tenantName;
  final InvoiceCenterTab initialTab;

  @override
  State<InvoiceRecordsPage> createState() => _InvoiceRecordsPageState();
}

class _InvoiceRecordsPageState extends State<InvoiceRecordsPage> {
  late bool _applying;

  @override
  void initState() {
    super.initState();
    _applying = widget.initialTab == InvoiceCenterTab.apply;
  }

  @override
  void didUpdateWidget(covariant InvoiceRecordsPage oldWidget) {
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
                key: const ValueKey('invoice-apply-back'),
                tooltip: '返回开票',
                onPressed: () => setState(() => _applying = false),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              const Expanded(
                child: AccountPageHeader(
                  title: '申请开票',
                  description: '按充值金额或消耗金额提交开票申请，审核进度可在开票记录中查看。',
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          InvoiceCenterPanel(
            key: const ValueKey('invoice-apply-panel'),
            store: widget.billingStore,
            tenantName: widget.tenantName,
            initialTab: InvoiceCenterTab.apply,
            showTabs: false,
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
            description: '查看开票记录与审核进度，支持下载和作废。',
            actions: [
              AccountPrimaryButton(
                key: const ValueKey('invoice-apply-open'),
                label: '申请开票',
                icon: Icons.request_quote_outlined,
                onPressed: () => setState(() => _applying = true),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          InvoiceCenterPanel(
            key: const ValueKey('invoice-records-panel'),
            store: widget.billingStore,
            tenantName: widget.tenantName,
            initialTab: InvoiceCenterTab.records,
            showTabs: false,
          ),
        ],
      ),
    );
  }
}
