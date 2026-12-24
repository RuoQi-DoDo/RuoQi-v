import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_action_dialog.dart';
import '../../operations_store.dart';
import '../../shared/audit_dialogs/audit_detail_dialog.dart';
import '../../shared/audit_dialogs/audit_form_optional_dialog.dart';
import '../../shared/audit_dialogs/audit_form_required_dialog.dart';

/// 变更审核（运营后台）——审核客户订阅套餐变更申请。
class SubscriptionChangeAuditPage extends StatelessWidget {
  const SubscriptionChangeAuditPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('变更审核')),
      body: SubscriptionChangeAuditBody(store: store),
    );
  }
}

/// 变更审核正文（供运营后台对话框右侧内容区内嵌展示）。
class SubscriptionChangeAuditBody extends StatefulWidget {
  const SubscriptionChangeAuditBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<SubscriptionChangeAuditBody> createState() =>
      _SubscriptionChangeAuditBodyState();
}

class _SubscriptionChangeAuditBodyState
    extends State<SubscriptionChangeAuditBody> {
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
  void didUpdateWidget(covariant SubscriptionChangeAuditBody oldWidget) {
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
        final records = _store.changeRequests
            .where(
              (record) =>
                  (_status == '全部' || record.status == _status) &&
                  _matches(record, _query),
            )
            .toList(growable: false);
        final pending = _store.changeRequests
            .where((item) => item.status == '待审核')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '变更审核',
                description: '审核客户提交的订阅套餐升级、降级与配置变更申请。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待审核变更',
                    value: '$pending',
                    note: '等待运营确认生效',
                    highlight: pending > 0,
                  ),
                  ReviewMetricCard(
                    label: '变更申请总数',
                    value: '${_store.changeRequests.length}',
                    note: '当前列表全部记录',
                  ),
                  ReviewMetricCard(
                    label: '已通过',
                    value:
                        '${_store.changeRequests.where((item) => item.status == '审核通过').length}',
                    note: '已同步到订阅套餐',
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
                            title: '订阅变更申请',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${_store.changeRequests.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            hintText: '搜索客户、应用、实例或套餐',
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
                                '审核通过',
                                '审核未通过',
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
                        icon: Icons.published_with_changes_outlined,
                        title: '暂无符合条件的变更申请',
                        description: '调整搜索关键词或审核状态后重试。',
                      )
                    else
                      for (final (index, record) in records.indexed) ...[
                        _ChangeAuditRow(
                          record: record,
                          onView: () => _view(record),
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

  bool _matches(OperationsChangeRequest record, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      record.id,
      record.customerName,
      record.appName,
      record.instanceName,
      record.fromPlan,
      record.toPlan,
      record.status,
    ].any((text) => text.toLowerCase().contains(value));
  }

  void _view(OperationsChangeRequest record) {
    showOperationsActionDialog(
      context,
      title: '审核详情',
      child: AuditDetailDialog(
        subtitle: '${record.customerName} · ${record.appName} · ${record.id}',
        status: record.status,
        remark:
            '${record.fromPlan} → ${record.toPlan}，生效日期 ${record.effectiveDate}；'
            '${record.reason}',
      ),
      size: const Size(700, 600),
    );
  }

  void _approve(OperationsChangeRequest record) {
    showOperationsActionDialog(
      context,
      title: '审核',
      child: AuditFormOptionalDialog(
        subtitle:
            '${record.customerName} · ${record.fromPlan} → ${record.toPlan}',
        onConfirm: (note) {
          _store.resolveChangeRequest(record.id, true, note: note);
          showAccountToast(context, '${record.customerName} 的套餐变更已通过');
        },
      ),
      size: const Size(700, 600),
    );
  }

  void _reject(OperationsChangeRequest record) {
    showOperationsActionDialog(
      context,
      title: '审核',
      child: AuditFormRequiredDialog(
        subtitle:
            '${record.customerName} · ${record.fromPlan} → ${record.toPlan}',
        confirmLabel: '拒绝',
        onConfirm: (note) {
          _store.resolveChangeRequest(record.id, false, note: note);
          showAccountToast(context, '${record.customerName} 的套餐变更已拒绝');
        },
      ),
      size: const Size(700, 600),
    );
  }
}

class _ChangeAuditRow extends StatelessWidget {
  const _ChangeAuditRow({
    required this.record,
    required this.onView,
    required this.onApprove,
    required this.onReject,
  });

  final OperationsChangeRequest record;
  final VoidCallback onView;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final pending = record.status == '待审核';
    final color = record.status == '审核通过'
        ? accountGreen
        : record.status == '审核未通过'
        ? accountRed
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
            child: Icon(Icons.swap_calls_rounded, color: color, size: 21),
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
                  '${record.fromPlan} → ${record.toPlan} · 生效日 ${record.effectiveDate} · '
                  '${record.submittedAt}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.instanceName} · ${record.reason}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
              ],
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.xs,
            children: [
              TextButton(onPressed: onView, child: const Text('查看')),
              if (pending) ...[
                FilledButton(onPressed: onApprove, child: const Text('通过')),
                OutlinedButton(onPressed: onReject, child: const Text('拒绝')),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
