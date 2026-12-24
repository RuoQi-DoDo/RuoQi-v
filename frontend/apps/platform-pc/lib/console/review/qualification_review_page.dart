// 平台端：企业资质审核列表与详情。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import 'review_store.dart';
import 'widgets/review_widgets.dart';

const _qualificationStatusFilters = ['全部', '审核中', '材料待补充', '审核通过', '审核未通过'];

class QualificationReviewPage extends StatefulWidget {
  const QualificationReviewPage({
    super.key,
    required this.store,
    this.readOnly = false,
    this.pageTitle = '资质审核',
    this.description = '审核企业主体的平台准入资质、法定代表人证件和企业主体材料。',
    this.listTitle = '企业资质审核列表',
  });

  final PlatformReviewStore store;
  final bool readOnly;
  final String pageTitle;
  final String description;
  final String listTitle;

  @override
  State<QualificationReviewPage> createState() =>
      _QualificationReviewPageState();
}

class _QualificationReviewPageState extends State<QualificationReviewPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = '全部';
  String? _selectedId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final selected = _selectedRecord;
        if (selected != null) return _buildDetail(context, selected);
        return _buildList(context);
      },
    );
  }

  QualificationReviewRecord? get _selectedRecord {
    final id = _selectedId;
    if (id == null) return null;
    for (final record in widget.store.qualifications) {
      if (record.id == id) return record;
    }
    return null;
  }

  Widget _buildList(BuildContext context) {
    final records = widget.store.qualifications
        .where(
          (record) =>
              (_statusFilter == '全部' || record.status == _statusFilter) &&
              _matchesQuery(record, _query),
        )
        .toList(growable: false);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: widget.pageTitle,
            description: widget.description,
          ),
          const SizedBox(height: RuQiSpacing.lg),
          _buildMetrics(),
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(RuQiSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AccountSectionTitle(
                        title: widget.listTitle,
                        description:
                            '筛选结果 ${records.length} 条 · 共 '
                            '${widget.store.qualifications.length} 条',
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      RuQiSearchField(
                        key: const ValueKey('qualification-review-search'),
                        hintText: '搜索企业名称、注册编号、法定代表人或证件信息',
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      Wrap(
                        spacing: RuQiSpacing.xs,
                        runSpacing: RuQiSpacing.xs,
                        children: [
                          for (final status in _qualificationStatusFilters)
                            ChoiceChip(
                              key: ValueKey(
                                'qualification-status-filter-$status',
                              ),
                              label: Text(status),
                              selected: _statusFilter == status,
                              onSelected: (_) =>
                                  setState(() => _statusFilter = status),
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
                    title: '暂无符合条件的资质记录',
                    description: '调整搜索关键词或审核状态后重试。',
                  )
                else
                  for (final (index, record) in records.indexed) ...[
                    Builder(
                      builder: (context) {
                        final linkedApps = widget.store.qualificationStore
                            .linksForQualification(record.id);
                        return ReviewListRow(
                          key: ValueKey(
                            'qualification-review-row-${record.id}',
                          ),
                          icon: Icons.business_outlined,
                          iconColor: context.accountPrimary,
                          title: record.companyName,
                          subtitle:
                              '${record.registrationNumber} · '
                              '${record.legalRepresentative} · '
                              '${record.documentType} '
                              '${record.maskedDocumentNumber}',
                          description:
                              '有效期 ${record.validity} · '
                              '提交于 ${record.submittedAt} · '
                              '关联应用 ${linkedApps.length} 个 · '
                              '${record.note}',
                          status: record.status,
                          actionLabel: widget.readOnly ? '查看' : null,
                          onOpen: () => setState(() => _selectedId = record.id),
                        );
                      },
                    ),
                    if (index != records.length - 1) const Divider(height: 1),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetail(BuildContext context, QualificationReviewRecord record) {
    final approved = record.status == '审核通过';
    final materialMissing = record.status == '材料待补充';
    final linkedApps = widget.store.qualificationStore.linksForQualification(
      record.id,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              OutlinedButton.icon(
                key: const ValueKey('qualification-review-back'),
                onPressed: () => setState(() => _selectedId = null),
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: Text('返回${widget.pageTitle}'),
              ),
              const Spacer(),
              AccountStatusDot(
                label: record.status,
                color: reviewStatusColor(record.status),
                filled: true,
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          Text(
            record.companyName,
            style: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            '${widget.readOnly ? '企业资质' : '企业资质审核'} · '
            '${record.id} · ${record.registrationNumber}',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: accountMuted(context)),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          ReviewSectionPanel(
            title: '企业主体',
            description: '申请主体及其平台登记信息。',
            children: [
              ReviewDetailRow(label: '所属客户', value: record.customerName),
              ReviewDetailRow(label: '企业名称', value: record.companyName),
              ReviewDetailRow(label: '注册编号', value: record.registrationNumber),
              ReviewDetailRow(
                label: '法定代表人',
                value: record.legalRepresentative,
              ),
              ReviewDetailRow(
                label: '资质状态',
                value: record.status,
                valueColor: reviewStatusColor(record.status),
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          ReviewSectionPanel(
            title: '关联客户应用',
            description: linkedApps.isEmpty
                ? '当前资质尚未关联客户应用。'
                : '该主体下已登记 ${linkedApps.length} 个客户应用，运行状态实时同步。',
            children: linkedApps.isEmpty
                ? const [
                    ReviewDetailRow(
                      label: '关联状态',
                      value: '暂未关联应用',
                      showDivider: false,
                    ),
                  ]
                : [
                    for (final (index, link) in linkedApps.indexed)
                      ReviewDetailRow(
                        label: link.appName,
                        value: '${link.customerName} · ${link.status}',
                        showDivider: index != linkedApps.length - 1,
                      ),
                  ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          ReviewSectionPanel(
            title: '法定代表人证件',
            description: '平台仅展示必要信息，证件号码已脱敏。',
            children: [
              ReviewDetailRow(label: '证件类型', value: record.documentType),
              ReviewDetailRow(
                label: '证件号码',
                value: record.maskedDocumentNumber,
              ),
              ReviewDetailRow(
                label: '证件有效期',
                value: record.validity,
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          ReviewSectionPanel(
            title: '审核材料',
            description: '企业主体、服务能力和材料一致性检查。',
            children: [
              ReviewDetailRow(
                label: '企业注册证明',
                value: materialMissing ? '待补充' : '已上传 · 清晰',
                valueColor: materialMissing ? accountOrange : null,
              ),
              const ReviewDetailRow(label: '服务能力说明', value: '已提交'),
              ReviewDetailRow(
                label: '主体一致性',
                value: record.status == '审核未通过' ? '不一致' : '通过',
                valueColor: record.status == '审核未通过'
                    ? accountRed
                    : accountGreen,
              ),
              ReviewDetailRow(
                label: '资质说明',
                value: record.note,
                showDivider: false,
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          ReviewSectionPanel(
            title: '审核记录',
            children: [
              ReviewDetailRow(label: '提交时间', value: record.submittedAt),
              ReviewDetailRow(
                label: '审核备注',
                value: record.reviewNote ?? '暂无审核备注',
                showDivider: false,
              ),
            ],
          ),
          if (!approved && !widget.readOnly) ...[
            const SizedBox(height: RuQiSpacing.md),
            Row(
              children: [
                OutlinedButton(
                  key: const ValueKey('qualification-request-supplement'),
                  onPressed: () => _requestSupplement(record),
                  child: const Text('要求补充材料'),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                OutlinedButton(
                  key: const ValueKey('qualification-reject'),
                  onPressed: () => _reject(record),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  ),
                  child: const Text('拒绝'),
                ),
                const Spacer(),
                FilledButton(
                  key: const ValueKey('qualification-approve'),
                  onPressed: () => _approve(record),
                  child: const Text('通过审核'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  bool _matchesQuery(QualificationReviewRecord record, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      record.id,
      record.companyName,
      record.registrationNumber,
      record.legalRepresentative,
      record.documentType,
      record.documentNumber,
      record.maskedDocumentNumber,
      record.validity,
      record.status,
      record.note,
      record.reviewNote ?? '',
      record.customerName,
      ...widget.store.qualificationStore
          .linksForQualification(record.id)
          .map((link) => link.appName),
    ].any((item) => item.toLowerCase().contains(value));
  }

  Widget _buildMetrics() {
    if (widget.readOnly) {
      final pending =
          widget.store.pendingQualificationCount +
          widget.store.supplementQualificationCount;
      return Wrap(
        spacing: RuQiSpacing.md,
        runSpacing: RuQiSpacing.md,
        children: [
          ReviewMetricCard(
            label: '资质总数',
            value: '${widget.store.qualifications.length}',
            note: '已登记的企业资质档案',
          ),
          ReviewMetricCard(
            label: '有效资质',
            value: '${widget.store.approvedQualificationCount}',
            note: '审核通过且可用于订阅',
          ),
          ReviewMetricCard(
            label: '待处理资质',
            value: '$pending',
            note: '含审核中与待补充材料',
            highlight: pending > 0,
          ),
        ],
      );
    }
    return Wrap(
      spacing: RuQiSpacing.md,
      runSpacing: RuQiSpacing.md,
      children: [
        ReviewMetricCard(
          label: '待审核资质',
          value: '${widget.store.pendingQualificationCount}',
          note: '当前等待平台核验',
          highlight: widget.store.pendingQualificationCount > 0,
        ),
        ReviewMetricCard(
          label: '材料待补充',
          value: '${widget.store.supplementQualificationCount}',
          note: '需通知申请方补充材料',
        ),
        ReviewMetricCard(
          label: '已通过资质',
          value: '${widget.store.approvedQualificationCount}',
          note: '可在订阅审核中复用',
        ),
      ],
    );
  }

  void _approve(QualificationReviewRecord record) {
    widget.store.approveQualification(record.id);
    setState(() => _selectedId = null);
    showAccountToast(context, '已通过 ${record.companyName} 的资质审核');
  }

  Future<void> _requestSupplement(QualificationReviewRecord record) async {
    final note = await showReviewReasonDialog(
      context,
      title: '要求补充资质材料',
      subtitle: '${record.companyName} · ${record.registrationNumber}',
      label: '补充要求',
      hintText: '列明需补充的材料、信息或澄清事项',
      confirmLabel: '发送补充要求',
    );
    if (!mounted || note == null) return;
    widget.store.requestQualificationSupplement(record.id, note: note);
    setState(() => _selectedId = null);
    showAccountToast(context, '已通知申请方补充资质材料');
  }

  Future<void> _reject(QualificationReviewRecord record) async {
    final note = await showReviewReasonDialog(
      context,
      title: '拒绝资质审核',
      subtitle: '${record.companyName} · ${record.registrationNumber}',
      label: '拒绝原因',
      hintText: '说明企业主体、证件或材料不一致的具体问题',
      confirmLabel: '确认拒绝',
      danger: true,
    );
    if (!mounted || note == null) return;
    widget.store.rejectQualification(record.id, note: note);
    setState(() => _selectedId = null);
    showAccountToast(context, '已拒绝 ${record.companyName} 的资质审核');
  }
}
