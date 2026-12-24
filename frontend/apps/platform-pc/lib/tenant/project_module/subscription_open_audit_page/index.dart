// 运营后台：订阅审核列表与详情。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/review_store.dart';
import '../../../console/review/widgets/review_widgets.dart';

const _subscriptionOpenStatusFilters = [
  '全部',
  '待资料审核',
  '材料待补充',
  '待准入审核',
  '审核通过',
  '审核未通过',
];

class SubscriptionOpenAuditPage extends StatefulWidget {
  const SubscriptionOpenAuditPage({super.key, required this.store});

  final PlatformReviewStore store;

  @override
  State<SubscriptionOpenAuditPage> createState() =>
      _SubscriptionOpenAuditPageState();
}

class _SubscriptionOpenAuditPageState extends State<SubscriptionOpenAuditPage> {
  final _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = '全部';
  String _appFilter = '全部应用';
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
        if (selected != null) {
          return _SubscriptionOpenAuditDetail(
            key: ValueKey('subscription-open-audit-detail-${selected.id}'),
            record: selected,
            store: widget.store,
            onBack: () => setState(() => _selectedId = null),
          );
        }
        return _buildList(context);
      },
    );
  }

  AppReviewRecord? get _selectedRecord {
    final id = _selectedId;
    if (id == null) return null;
    for (final record in widget.store.applications) {
      if (record.id == id) return record;
    }
    return null;
  }

  Widget _buildList(BuildContext context) {
    final records = widget.store.applications
        .where(
          (record) =>
              (_statusFilter == '全部' || record.status == _statusFilter) &&
              (_appFilter == '全部应用' || record.appName == _appFilter) &&
              _matchesQuery(record, _query),
        )
        .toList(growable: false);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '订阅审核',
            description: '仅审核需要平台准入的应用；商城等用户授权型应用在业务端确认授权后直接生效。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Wrap(
            spacing: RuQiSpacing.md,
            runSpacing: RuQiSpacing.md,
            children: [
              ReviewMetricCard(
                label: '待审核申请',
                value: '${widget.store.pendingApplicationCount}',
                note: '含待补充材料记录',
                highlight: widget.store.pendingApplicationCount > 0,
              ),
              ReviewMetricCard(
                label: '待补充材料',
                value:
                    '${widget.store.applications.where((record) => record.status == '材料待补充').length}',
                note: '需通知申请方补交资料',
              ),
              ReviewMetricCard(
                label: '已通过审核',
                value: '${widget.store.approvedApplicationCount}',
                note: '资质与业务准入均通过',
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 19,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Text(
                        '访问方式由应用策略决定：TospinoMall 走用户授权，不进入本审核列表；'
                        'TosWMS、TosERP、Tos 快递等平台审核型应用仍需完成资料审核和业务准入确认。',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: accountMuted(context),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AccountSectionTitle(
                        title: '订阅审核列表',
                        description:
                            '筛选结果 ${records.length} 条 · 共 '
                            '${widget.store.applications.length} 条',
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      RuQiSearchField(
                        key: const ValueKey('subscription-open-audit-search'),
                        hintText: '搜索应用、企业、订阅名称、申请编号或联系人',
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      Text(
                        '应用',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: accountMuted(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: RuQiSpacing.xs),
                      Wrap(
                        spacing: RuQiSpacing.xs,
                        runSpacing: RuQiSpacing.xs,
                        children: [
                          ChoiceChip(
                            key: const ValueKey(
                              'subscription-open-audit-app-filter-全部应用',
                            ),
                            label: const Text('全部应用'),
                            selected: _appFilter == '全部应用',
                            onSelected: (_) =>
                                setState(() => _appFilter = '全部应用'),
                          ),
                          for (final app in reviewAppDefinitions)
                            ChoiceChip(
                              key: ValueKey(
                                'subscription-open-audit-app-filter-${app.name}',
                              ),
                              label: Text(app.name),
                              selected: _appFilter == app.name,
                              onSelected: (_) =>
                                  setState(() => _appFilter = app.name),
                            ),
                        ],
                      ),
                      const SizedBox(height: RuQiSpacing.sm),
                      Text(
                        '申请状态',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: accountMuted(context),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: RuQiSpacing.xs),
                      Wrap(
                        spacing: RuQiSpacing.xs,
                        runSpacing: RuQiSpacing.xs,
                        children: [
                          for (final status in _subscriptionOpenStatusFilters)
                            ChoiceChip(
                              key: ValueKey(
                                'subscription-open-audit-status-filter-$status',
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
                    icon: Icons.assignment_turned_in_outlined,
                    title: '暂无符合条件的订阅申请',
                    description: '调整应用、审核状态或搜索关键词后重试。',
                  )
                else
                  for (final (index, record) in records.indexed) ...[
                    _buildRecordRow(context, record),
                    if (index != records.length - 1) const Divider(height: 1),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecordRow(BuildContext context, AppReviewRecord record) {
    final app = _appDefinition(record.appId);
    final fields = record.appFields.entries
        .map((entry) => '${entry.key} ${entry.value}')
        .join(' · ');
    return ReviewListRow(
      key: ValueKey('subscription-open-audit-row-${record.id}'),
      icon: app.icon,
      iconColor: app.color,
      title: '${record.appName} · ${record.companyName}',
      subtitle:
          '${record.id} · ${record.entryName} · ${record.cooperationIdentity}',
      description:
          '$fields\n关联资质：${record.qualificationStatus} · '
          '提交于 ${record.submittedAt}',
      status: record.status,
      onOpen: () => setState(() => _selectedId = record.id),
    );
  }

  bool _matchesQuery(AppReviewRecord record, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      record.id,
      record.appId,
      record.appName,
      record.entryName,
      record.cooperationIdentity,
      record.companyName,
      record.registrationNumber,
      record.contactName,
      record.contactEmail,
      record.contactPhone,
      record.status,
      record.qualificationStatus,
      record.note,
      record.reviewNote ?? '',
      ...record.appFields.keys,
      ...record.appFields.values,
    ].any((item) => item.toLowerCase().contains(value));
  }
}

class _SubscriptionOpenAuditDetail extends StatefulWidget {
  const _SubscriptionOpenAuditDetail({
    super.key,
    required this.record,
    required this.store,
    required this.onBack,
  });

  final AppReviewRecord record;
  final PlatformReviewStore store;
  final VoidCallback onBack;

  @override
  State<_SubscriptionOpenAuditDetail> createState() =>
      _SubscriptionOpenAuditDetailState();
}

class _SubscriptionOpenAuditDetailState
    extends State<_SubscriptionOpenAuditDetail> {
  late int _step;

  AppReviewRecord get _record => widget.record;
  bool get _approved => _record.status == '审核通过';

  @override
  void initState() {
    super.initState();
    _step = _record.status == '待准入审核' || _record.status == '审核通过' ? 1 : 0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final app = _appDefinition(_record.appId);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              OutlinedButton.icon(
                key: const ValueKey('subscription-open-audit-back'),
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 16),
                label: const Text('返回订阅审核'),
              ),
              const Spacer(),
              AccountStatusDot(
                label: _record.status,
                color: reviewStatusColor(_record.status),
                filled: true,
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: app.color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(app.icon, color: app.color, size: 24),
              ),
              const SizedBox(width: RuQiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _record.companyName,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_record.appName} · ${_record.entryName} · '
                      '${_record.id}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accountMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Row(
            children: [
              Expanded(
                child: _ReviewStepTile(
                  number: '01',
                  title: '资料审核',
                  state: _step == 0
                      ? '当前步骤'
                      : _approved
                      ? '已完成'
                      : '已通过',
                  active: _step == 0,
                  completed: _step > 0 || _approved,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(
                  Icons.arrow_forward_rounded,
                  size: 17,
                  color: accountMuted(context),
                ),
              ),
              Expanded(
                child: _ReviewStepTile(
                  number: '02',
                  title: '业务准入',
                  state: _approved
                      ? '已完成'
                      : _step == 1
                      ? '当前步骤'
                      : '待进行',
                  active: _step == 1,
                  completed: _approved,
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          if (_step == 0)
            ..._buildMaterialsSections()
          else
            ..._buildAdmissionSections(),
          const SizedBox(height: RuQiSpacing.sm),
          _buildActions(context),
        ],
      ),
    );
  }

  List<Widget> _buildMaterialsSections() {
    return [
      ReviewSectionPanel(
        title: '应用与申请信息',
        description: '申请方向、合作身份与该应用专属信息。',
        children: [
          ReviewDetailRow(label: '入驻应用', value: _record.appName),
          ReviewDetailRow(label: '入驻名称', value: _record.entryName),
          ReviewDetailRow(label: '合作身份', value: _record.cooperationIdentity),
          for (final (index, entry) in _record.appFields.entries.indexed)
            ReviewDetailRow(
              label: entry.key,
              value: entry.value,
              showDivider: index != _record.appFields.length - 1,
            ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      ReviewSectionPanel(
        title: '企业主体',
        description: '申请企业的登记信息与关联资质状态。',
        children: [
          ReviewDetailRow(label: '企业法定名称', value: _record.companyName),
          ReviewDetailRow(label: '注册编号', value: _record.registrationNumber),
          ReviewDetailRow(
            label: '关联企业资质',
            value: _record.qualificationStatus,
            valueColor: reviewStatusColor(_record.qualificationStatus),
          ),
          ReviewDetailRow(
            label: '申请说明',
            value: _record.note,
            showDivider: false,
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      ReviewSectionPanel(
        title: '业务联系人',
        description: '用于资质审核、合同沟通和合作通知。',
        children: [
          ReviewDetailRow(label: '联系人姓名', value: _record.contactName),
          ReviewDetailRow(label: '工作邮箱', value: _record.contactEmail),
          ReviewDetailRow(label: '联系电话', value: _record.contactPhone),
          ReviewDetailRow(
            label: '审核备注',
            value: _record.reviewNote ?? '暂无审核备注',
            showDivider: false,
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      ReviewSectionPanel(
        title: '资料审核记录',
        children: [
          ReviewDetailRow(label: '提交时间', value: _record.submittedAt),
          ReviewDetailRow(
            label: '当前状态',
            value: _record.status,
            valueColor: reviewStatusColor(_record.status),
            showDivider: false,
          ),
        ],
      ),
    ];
  }

  List<Widget> _buildAdmissionSections() {
    return [
      ReviewSectionPanel(
        title: '业务准入确认',
        description: '确认企业资质、合作身份与应用业务能力相匹配。',
        children: [
          ReviewDetailRow(label: '入驻应用', value: _record.appName),
          ReviewDetailRow(label: '合作身份', value: _record.cooperationIdentity),
          for (final (index, entry) in _record.appFields.entries.indexed)
            ReviewDetailRow(
              label: entry.key,
              value: entry.value,
              showDivider: index != _record.appFields.length - 1,
            ),
          ReviewDetailRow(
            label: '企业资质',
            value: _record.qualificationStatus,
            valueColor: reviewStatusColor(_record.qualificationStatus),
          ),
          ReviewDetailRow(
            label: '准入状态',
            value: _record.status,
            valueColor: reviewStatusColor(_record.status),
          ),
          const ReviewDetailRow(
            label: '审核内容',
            value: '企业资质、合作身份与拟开展应用业务能力',
            showDivider: false,
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      ReviewSectionPanel(
        title: '申请时间线',
        children: [
          const ReviewDetailRow(label: '01 提交申请', value: '已完成'),
          ReviewDetailRow(
            label: '02 资料审核',
            value: _record.status == '材料待补充' ? '待补充' : '已通过',
            valueColor: _record.status == '材料待补充'
                ? accountOrange
                : accountGreen,
          ),
          ReviewDetailRow(
            label: '03 业务准入',
            value: _approved ? '已完成' : '当前步骤',
            valueColor: _approved ? accountGreen : context.accountPrimary,
          ),
          ReviewDetailRow(
            label: '审核备注',
            value: _record.reviewNote ?? '暂无审核备注',
            showDivider: false,
          ),
        ],
      ),
    ];
  }

  Widget _buildActions(BuildContext context) {
    if (_step == 0) {
      return Row(
        children: [
          if (!_approved) ...[
            OutlinedButton(
              key: const ValueKey('subscription-open-audit-request-supplement'),
              onPressed: _requestSupplement,
              child: const Text('要求补充材料'),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            OutlinedButton(
              key: const ValueKey('subscription-open-audit-reject'),
              onPressed: _reject,
              style: OutlinedButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('拒绝'),
            ),
          ],
          const Spacer(),
          if (!_approved)
            FilledButton(
              key: const ValueKey('subscription-open-audit-approve-materials'),
              onPressed: _approveMaterials,
              child: const Text('通过资料审核'),
            ),
        ],
      );
    }
    return Row(
      children: [
        OutlinedButton(
          key: const ValueKey('subscription-open-audit-previous'),
          onPressed: () => setState(() => _step = 0),
          child: const Text('上一步'),
        ),
        const Spacer(),
        if (!_approved) ...[
          OutlinedButton(
            onPressed: _reject,
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('拒绝'),
          ),
          const SizedBox(width: RuQiSpacing.sm),
          FilledButton(
            key: const ValueKey('subscription-open-audit-approve-admission'),
            onPressed: _approveAdmission,
            child: const Text('通过准入审核'),
          ),
        ],
      ],
    );
  }

  void _approveMaterials() {
    widget.store.approveApplicationMaterials(_record.id);
    setState(() => _step = 1);
  }

  void _approveAdmission() {
    widget.store.approveApplicationAdmission(_record.id);
    showAccountToast(context, '${_record.appName} 订阅申请已通过审核');
    widget.onBack();
  }

  Future<void> _requestSupplement() async {
    final note = await showReviewReasonDialog(
      context,
      title: '要求补充订阅材料',
      subtitle:
          '${_record.companyName} · ${_record.appName} · ${_record.entryName}',
      label: '补充要求',
      hintText: '列明需要补充的企业资料、应用能力说明或业务信息',
      confirmLabel: '发送补充要求',
    );
    if (!mounted || note == null) return;
    widget.store.requestApplicationSupplement(_record.id, note: note);
    showAccountToast(context, '已通知申请方补充材料');
    widget.onBack();
  }

  Future<void> _reject() async {
    final note = await showReviewReasonDialog(
      context,
      title: '拒绝订阅申请',
      subtitle:
          '${_record.companyName} · ${_record.appName} · ${_record.entryName}',
      label: '拒绝原因',
      hintText: '说明企业资质、应用能力或业务匹配度不符合准入要求的原因',
      confirmLabel: '确认拒绝',
      danger: true,
    );
    if (!mounted || note == null) return;
    widget.store.rejectApplication(_record.id, note: note);
    showAccountToast(context, '已拒绝 ${_record.appName} 订阅申请');
    widget.onBack();
  }
}

class _ReviewStepTile extends StatelessWidget {
  const _ReviewStepTile({
    required this.number,
    required this.title,
    required this.state,
    required this.active,
    required this.completed,
  });

  final String number;
  final String title;
  final String state;
  final bool active;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(RuQiSpacing.md),
      decoration: BoxDecoration(
        color: active
            ? context.accountPrimary.withValues(alpha: 0.08)
            : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: active
              ? context.accountPrimary.withValues(alpha: 0.35)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active
                  ? context.accountPrimary
                  : completed
                  ? accountGreen.withValues(alpha: 0.15)
                  : theme.colorScheme.surfaceContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: theme.textTheme.labelSmall?.copyWith(
                color: active
                    ? theme.colorScheme.onPrimary
                    : completed
                    ? accountGreen
                    : accountMuted(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  state,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: active
                        ? context.accountPrimary
                        : completed
                        ? accountGreen
                        : accountMuted(context),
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

ReviewAppDefinition _appDefinition(String id) {
  for (final app in reviewAppDefinitions) {
    if (app.id == id) return app;
  }
  return reviewAppDefinitions.first;
}
