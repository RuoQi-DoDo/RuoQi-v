import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// 开户审核（运营后台）——受理新客户空间开户申请。
class TenantAuditPage extends StatelessWidget {
  const TenantAuditPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('开户审核')),
      body: TenantAuditBody(store: store),
    );
  }
}

/// 开户审核正文（供运营后台对话框右侧内容区内嵌展示）。
class TenantAuditBody extends StatefulWidget {
  const TenantAuditBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TenantAuditBody> createState() => _TenantAuditBodyState();
}

class _TenantAuditBodyState extends State<TenantAuditBody> {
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
  void didUpdateWidget(covariant TenantAuditBody oldWidget) {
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
        final records = _store.onboardings
            .where(
              (record) =>
                  (_status == '全部' || record.status == _status) &&
                  _matches(record, _query),
            )
            .toList(growable: false);
        final pending = _store.onboardings
            .where((item) => item.status == '待审核' || item.status == '待补充')
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '开户审核',
                description: '核验企业主体与申请人资料，决定是否开通客户空间。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待处理申请',
                    value: '$pending',
                    note: '含待补充资料记录',
                    highlight: pending > 0,
                  ),
                  ReviewMetricCard(
                    label: '待审核',
                    value:
                        '${_store.onboardings.where((item) => item.status == '待审核').length}',
                    note: '等待平台首次审核',
                  ),
                  ReviewMetricCard(
                    label: '审核通过',
                    value:
                        '${_store.onboardings.where((item) => item.status == '审核通过').length}',
                    note: '已开通客户空间',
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
                            title: '开户申请',
                            description:
                                '筛选结果 ${records.length} 条 · 共 '
                                '${_store.onboardings.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('onboarding-audit-search'),
                            hintText: '搜索企业名称、申请编号、联系人或邮箱',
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
                                '待补充',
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
                        icon: Icons.fact_check_outlined,
                        title: '暂无符合条件的开户申请',
                        description: '调整搜索关键词或审核状态后重试。',
                      )
                    else
                      for (final (index, record) in records.indexed) ...[
                        _OnboardingRow(
                          record: record,
                          onApprove: () => _approve(record),
                          onSupplement: () => _requestSupplement(record),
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

  bool _matches(OperationsOnboarding record, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      record.id,
      record.companyName,
      record.applicant,
      record.email,
      record.status,
      record.note,
    ].any((item) => item.toLowerCase().contains(value));
  }

  Future<void> _approve(OperationsOnboarding record) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '通过开户申请',
      message: '通过后将为企业 ${record.companyName} 开通客户空间，并通知申请人。',
      confirmLabel: '通过审核',
    );
    if (!confirmed || !mounted) return;
    _store.resolveOnboarding(record.id, '审核通过');
    showAccountToast(context, '已通过 ${record.companyName} 的开户审核');
  }

  Future<void> _requestSupplement(OperationsOnboarding record) async {
    final note = await showReviewReasonDialog(
      context,
      title: '要求补充开户材料',
      subtitle: '说明需要补充的材料，申请人会在客户空间看到处理要求。',
      label: '补充要求',
      hintText: '例如：请补充最新营业执照与法人证件',
      confirmLabel: '发送补充要求',
    );
    if (note == null || !mounted) return;
    _store.resolveOnboarding(record.id, '待补充', note: note);
    showAccountToast(context, '已通知申请人补充开户材料');
  }

  Future<void> _reject(OperationsOnboarding record) async {
    final note = await showReviewReasonDialog(
      context,
      title: '拒绝开户申请',
      subtitle: '请填写拒绝原因，申请人可根据说明修改后重新提交。',
      label: '拒绝原因',
      hintText: '说明主体资料或申请信息不符合要求的原因',
      confirmLabel: '拒绝申请',
      danger: true,
    );
    if (note == null || !mounted) return;
    _store.resolveOnboarding(record.id, '审核未通过', note: note);
    showAccountToast(context, '已拒绝 ${record.companyName} 的开户申请');
  }
}

class _OnboardingRow extends StatelessWidget {
  const _OnboardingRow({
    required this.record,
    required this.onApprove,
    required this.onSupplement,
    required this.onReject,
  });

  final OperationsOnboarding record;
  final VoidCallback onApprove;
  final VoidCallback onSupplement;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final pending = record.status == '待审核' || record.status == '待补充';
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(
              Icons.business_outlined,
              size: 21,
              color: Theme.of(context).colorScheme.primary,
            ),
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
                      record.companyName,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    AccountStatusDot(
                      label: record.status,
                      color: _statusColor(record.status),
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.id} · 申请人：${record.applicant} · ${record.email} · '
                  '${record.submittedAt}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context)),
                ),
                const SizedBox(height: 5),
                Text(
                  record.note,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context), height: 1.45),
                ),
                if (record.reviewNote?.isNotEmpty == true) ...[
                  const SizedBox(height: 4),
                  Text(
                    '审核备注：${record.reviewNote}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: _statusColor(record.status)),
                  ),
                ],
              ],
            ),
          ),
          if (pending) ...[
            const SizedBox(width: RuQiSpacing.md),
            Wrap(
              spacing: RuQiSpacing.xs,
              children: [
                TextButton(
                  onPressed: onReject,
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('拒绝'),
                ),
                TextButton(onPressed: onSupplement, child: const Text('要求补充')),
                FilledButton(onPressed: onApprove, child: const Text('通过')),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      '审核通过' => accountGreen,
      '审核未通过' => accountRed,
      _ => accountOrange,
    };
  }
}
