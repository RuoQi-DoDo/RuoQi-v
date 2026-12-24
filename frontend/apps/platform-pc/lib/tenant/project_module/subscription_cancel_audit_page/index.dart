import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../../shared/audit_dialogs/audit_form_optional_dialog.dart';
import '../../shared/audit_dialogs/audit_form_required_dialog.dart';

/// 退订审核（运营后台）——处理订阅到期前退订申请。
class SubscriptionCancelAuditPage extends StatelessWidget {
  const SubscriptionCancelAuditPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('退订审核')),
      body: SubscriptionCancelAuditBody(store: store),
    );
  }
}

/// 退订审核正文（供运营后台对话框右侧内容区内嵌展示）。
class SubscriptionCancelAuditBody extends StatefulWidget {
  const SubscriptionCancelAuditBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<SubscriptionCancelAuditBody> createState() =>
      _SubscriptionCancelAuditBodyState();
}

class _SubscriptionCancelAuditBodyState
    extends State<SubscriptionCancelAuditBody> {
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String _query = '';
  String _status = '全部';

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
  }

  @override
  void didUpdateWidget(covariant SubscriptionCancelAuditBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final records = _store.cancelRequests
            .where(
              (record) =>
                  (_status == '全部' || record.status == _status) &&
                  _matches(record, _query),
            )
            .toList(growable: false);
        final pending = _store.cancelRequests
            .where((item) => item.status == '待审核')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '退订审核',
                description: '确认客户退订原因与到期时间，同意后订阅将在到期日停止续费。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待审核退订',
                    value: '$pending',
                    note: '需要运营确认是否同意',
                    highlight: pending > 0,
                  ),
                  ReviewMetricCard(
                    label: '退订申请总数',
                    value: '${_store.cancelRequests.length}',
                    note: '当前列表全部申请',
                  ),
                  ReviewMetricCard(
                    label: '退订待生效',
                    value:
                        '${_store.subscriptions.where((item) => item.status == '退订待生效').length}',
                    note: '已同步至订阅状态',
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(RuQiSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AccountSectionTitle(
                            title: '退订申请',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${_store.cancelRequests.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            hintText: '搜索客户、应用、实例或退订原因',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const [
                                '全部',
                                '待审核',
                                '已同意退订',
                                '已驳回',
                              ])
                                ChoiceChip(
                                  label: Text(status),
                                  selected: _status == status,
                                  onSelected: (_) =>
                                      setState(() => _status = status),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.unsubscribe_outlined,
                        title: '暂无符合条件的退订申请',
                        description: '调整搜索关键词或审核状态后重试。',
                      )
                    else
                      for (final (index, record) in records.indexed) ...[
                        _CancelAuditRow(
                          record: record,
                          onApprove: () => _approve(record),
                          onReject: () => _reject(record),
                        ),
                        if (index != records.length - 1)
                          const Divider(height: 1),
                      ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  bool _matches(OperationsCancelRequest record, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      record.id,
      record.customerName,
      record.appName,
      record.instanceName,
      record.plan,
      record.status,
      record.reason,
    ].any((text) => text.toLowerCase().contains(value));
  }

  void _approve(OperationsCancelRequest record) {
    showOperationsActionDialog(
      context,
      title: '审核',
      child: AuditFormOptionalDialog(
        subtitle:
            '${record.customerName} · ${record.appName} · '
            '到期日 ${record.renewDate}',
        onConfirm: (note) {
          _store.resolveCancelRequest(record.id, true, note: note);
          showAccountToast(context, '已同意 ${record.customerName} 的退订申请');
        },
      ),
      size: const Size(700, 600),
    );
  }

  void _reject(OperationsCancelRequest record) {
    showOperationsActionDialog(
      context,
      title: '审核',
      child: AuditFormRequiredDialog(
        subtitle:
            '${record.customerName} · ${record.appName} · '
            '到期日 ${record.renewDate}',
        confirmLabel: '驳回',
        onConfirm: (note) {
          _store.resolveCancelRequest(record.id, false, note: note);
          showAccountToast(context, '已驳回 ${record.customerName} 的退订申请');
        },
      ),
      size: const Size(700, 600),
    );
  }
}

class _CancelAuditRow extends StatelessWidget {
  const _CancelAuditRow({
    required this.record,
    required this.onApprove,
    required this.onReject,
  });

  final OperationsCancelRequest record;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final pending = record.status == '待审核';
    final color = record.status == '已同意退订'
        ? accountRed
        : record.status == '已驳回'
        ? accountGreen
        : accountOrange;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.event_busy_outlined, color: color, size: 21),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: RuQiSpacing.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${record.customerName} · ${record.appName}',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    AccountStatusDot(
                      label: record.status,
                      color: color,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.instanceName} · ${record.plan} · '
                  '到期日 ${record.renewDate} · ${record.submittedAt}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: 4),
                Text(
                  '退订原因：${record.reason}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
              ],
            ),
          ),
          if (pending) ...[
            const SizedBox(width: RuQiSpacing.md),
            Wrap(
              spacing: RuQiSpacing.xs,
              children: [
                FilledButton(onPressed: onApprove, child: const Text('同意退订')),
                OutlinedButton(onPressed: onReject, child: const Text('驳回')),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
