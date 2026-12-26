// 运营后台入口弹窗（手写，勿被 rp2flutter 生成逻辑覆盖）。
//
// 交互方式与 管理后台（系统管理）一致：点击左侧菜单项后，
// 在弹窗右侧内容区直接打开对应的真实业务页，不再 push 完整页面路由。
// 弹窗顶部为按规范 §6.7 实现的控制台导航栏（品牌 + 退出）；
// 菜单导航全部在左侧树形菜单中（板块 → 页面），来源为真实业务页。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../bootstrap/data_source.dart';
import '../console/review/review_store.dart';
import 'operations_nav.dart';
import 'operations_sidebar.dart';
import 'operations_store.dart';

const tenantConsoleRouteId = 'tenant';

/// 商业运营控制台入口弹窗。
class OperationsConsoleDialog {
  static Future<void> show(
    BuildContext context, {
    List<String> appLabels = const [],
    int selectedAppIndex = -1,
    ValueChanged<int>? onAppSelected,
    PlatformReviewStore? reviewStore,
    OperationsStore? operationsStore,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => _OperationsConsoleDialog(
        appLabels: appLabels,
        selectedAppIndex: selectedAppIndex,
        onAppSelected: onAppSelected,
        reviewStore: reviewStore,
        operationsStore: operationsStore,
      ),
    );
  }
}

OperationsNavItem? operationsNavItemById(String? id) {
  // 原“应用入驻审核”已并入“订阅与计费-订阅审核”，保留旧地址兼容跳转。
  // 原“申请开票”已并入“开票”的申请开票子视图，保留旧地址兼容跳转。
  // 原“支付规则”拆分为收款 / 付款策略，退款策略并入付款策略。
  // 退款已作为付款账单 / 付款审核的业务类型，旧退款菜单地址兼容跳转。
  final resolvedId = switch (id) {
    'application-review' => 'subscription-open-audit',
    'invoice-apply' => 'invoice-records',
    'refund-management' => 'payout-billing',
    'refund-billing' => 'payout-billing',
    'refund-review' => 'payout-review',
    'receipt-review' => 'receipt-confirmation',
    'payment-rules' => 'collection-rules',
    'refund-rules' => 'payout-rules',
    _ => id,
  };
  for (final section in operationsNavSections) {
    for (final item in section.items) {
      if (item.id == resolvedId) return item;
    }
  }
  return null;
}

/// URL 路由模式下的商业运营控制台。
class OperationsConsoleRoutePage extends StatefulWidget {
  const OperationsConsoleRoutePage({
    super.key,
    required this.selectedId,
    required this.onItemSelected,
    required this.onAppSelected,
    required this.onExit,
    this.appLabels = const [],
    this.selectedAppIndex = -1,
    this.reviewStore,
    this.operationsStore,
  });

  final String selectedId;
  final ValueChanged<String> onItemSelected;
  final ValueChanged<int>? onAppSelected;
  final VoidCallback onExit;
  final List<String> appLabels;
  final int selectedAppIndex;
  final PlatformReviewStore? reviewStore;
  final OperationsStore? operationsStore;

  @override
  State<OperationsConsoleRoutePage> createState() =>
      _OperationsConsoleRoutePageState();
}

class _OperationsConsoleRoutePageState
    extends State<OperationsConsoleRoutePage> {
  PlatformReviewStore? _fallbackReviewStore;
  OperationsStore? _fallbackOperationsStore;

  PlatformReviewStore get _reviewStore {
    return widget.reviewStore ??
        (_fallbackReviewStore ??= PlatformReviewStore());
  }

  OperationsStore get _operationsStore {
    return widget.operationsStore ??
        (_fallbackOperationsStore ??= OperationsStore());
  }

  @override
  void dispose() {
    _fallbackReviewStore?.dispose();
    _fallbackOperationsStore?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final legacyInvoiceApply = widget.selectedId == 'invoice-apply';
    final legacyRefundApply = widget.selectedId == 'refund-management';
    final selected =
        operationsNavItemById(widget.selectedId) ??
        operationsNavSections.first.items.first;
    final data = OperationsConsoleData(
      reviewStore: _reviewStore,
      operationsStore: _operationsStore,
      invoiceInitialTab: legacyInvoiceApply
          ? InvoiceCenterTab.apply
          : InvoiceCenterTab.records,
      refundInitialApply: legacyRefundApply,
    );
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: '商业运营',
            brandLabel: 'RuoQi-Platform',
            onExit: widget.onExit,
            appLabels: widget.appLabels,
            selectedAppIndex: widget.selectedAppIndex,
            onAppSelected: widget.onAppSelected,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OperationsSidebar(
                  selectedId: selected.label,
                  onSelected: (item) => widget.onItemSelected(item.id),
                ),
                Expanded(
                  child: ConsoleContentTheme(
                    child: Scaffold(
                      body: RuoQiDataSourceGate(
                        domainId: PlatformDataDomain.operations.id,
                        child: ColoredBox(
                          key: ValueKey(selected.id),
                          color: Theme.of(context).colorScheme.surface,
                          child: selected.builder(context, data),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OperationsConsoleDialog extends StatefulWidget {
  const _OperationsConsoleDialog({
    this.appLabels = const [],
    this.selectedAppIndex = -1,
    this.onAppSelected,
    this.reviewStore,
    this.operationsStore,
  });

  final List<String> appLabels;
  final int selectedAppIndex;
  final ValueChanged<int>? onAppSelected;
  final PlatformReviewStore? reviewStore;
  final OperationsStore? operationsStore;

  @override
  State<_OperationsConsoleDialog> createState() =>
      _OperationsConsoleDialogState();
}

class _OperationsConsoleDialogState extends State<_OperationsConsoleDialog> {
  OperationsNavItem? _selected;
  PlatformReviewStore? _fallbackReviewStore;
  OperationsStore? _fallbackOperationsStore;

  PlatformReviewStore get _reviewStore {
    return widget.reviewStore ??
        (_fallbackReviewStore ??= PlatformReviewStore());
  }

  OperationsStore get _operationsStore {
    return widget.operationsStore ??
        (_fallbackOperationsStore ??= OperationsStore());
  }

  @override
  void initState() {
    super.initState();
    // 默认打开第一个板块的第一个菜单项，与 管理后台 一致。
    final first = operationsNavSections.first;
    _selected = first.items.isEmpty ? null : first.items.first;
  }

  @override
  void dispose() {
    _fallbackReviewStore?.dispose();
    _fallbackOperationsStore?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    final data = OperationsConsoleData(
      reviewStore: _reviewStore,
      operationsStore: _operationsStore,
    );
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          // 顶部导航栏：品牌 + 退出
          ConsoleTopBar(
            title: '商业运营',
            brandLabel: 'RuoQi-Platform',
            onExit: () => Navigator.of(context).pop(),
            appLabels: widget.appLabels,
            selectedAppIndex: widget.selectedAppIndex,
            onAppSelected: widget.onAppSelected,
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 左侧菜单
                OperationsSidebar(
                  selectedId: selected?.label,
                  onSelected: (item) => setState(() => _selected = item),
                ),
                // 右侧内容区：展示选中菜单项对应的真实业务页
                Expanded(
                  child: ConsoleContentTheme(
                    child: Scaffold(
                      body: RuoQiDataSourceGate(
                        domainId: PlatformDataDomain.operations.id,
                        child: selected == null
                            ? ColoredBox(
                                color: Theme.of(context).colorScheme.surface,
                              )
                            : ColoredBox(
                                key: ValueKey(selected.label),
                                color: Theme.of(context).colorScheme.surface,
                                child: selected.builder(context, data),
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
