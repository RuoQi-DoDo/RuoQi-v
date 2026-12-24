// 资质管理：企业主体资质申请与审核进度。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import '../workspace_store.dart';
import 'widgets/qualification_application_view.dart';

class QualificationPage extends StatefulWidget {
  const QualificationPage({super.key, required this.consoleStore});

  final BusinessConsoleStore consoleStore;

  @override
  State<QualificationPage> createState() => _QualificationPageState();
}

class _QualificationPageState extends State<QualificationPage> {
  final _searchController = TextEditingController();
  String _query = '';
  bool _adding = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_adding) {
      return QualificationApplicationView(
        onBack: () => setState(() => _adding = false),
        onSubmitted: _submitQualification,
      );
    }

    return ListenableBuilder(
      listenable: widget.consoleStore,
      builder: (context, _) {
        final records = widget.consoleStore.qualifications
            .where((record) => _matchesQuery(record, _query))
            .toList(growable: false);
        final approvedCount = widget.consoleStore.qualifications
            .where((record) => record.status == '审核通过')
            .length;
        final filtered = _query.trim().isNotEmpty;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '资质管理',
                description: '管理企业主体资质、法人证件和平台审核材料；资质状态与平台客户应用实时关联。',
                actions: [
                  AccountPrimaryButton(
                    label: '新增资质',
                    icon: Icons.add_rounded,
                    onPressed: () => setState(() => _adding = true),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              AccountPanel(
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: accountGreen.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.verified_rounded,
                        color: accountGreen,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '企业资质记录',
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          SizedBox(height: 3),
                          Text('当前账号可维护多条企业资质；资质通过与平台客户应用绑定，审核通过后可用于订阅申请。'),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: RuQiSpacing.sm,
                      runSpacing: RuQiSpacing.xs,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          '关联应用 $_linkedApplicationCount 个',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: accountMuted(context)),
                        ),
                        Text(
                          '订阅申请 $_linkedSubscriptionCount 条',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: accountMuted(context)),
                        ),
                        AccountStatusDot(
                          label: '$approvedCount 已通过',
                          color: accountGreen,
                          filled: true,
                        ),
                      ],
                    ),
                  ],
                ),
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
                            title: '企业资质材料',
                            description: filtered
                                ? '筛选结果 ${records.length} 条 · 共 ${widget.consoleStore.qualifications.length} 条'
                                : '当前账号下的全部资质记录（${widget.consoleStore.qualifications.length}）',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          SizedBox(
                            width: double.infinity,
                            child: RuQiSearchField(
                              key: const ValueKey('qualification-list-search'),
                              hintText: '搜索企业名称、注册编号、法人、证件或审核状态',
                              controller: _searchController,
                              onChanged: (value) =>
                                  setState(() => _query = value.trim()),
                            ),
                          ),
                          if (filtered) ...[
                            const SizedBox(height: RuQiSpacing.sm),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: _resetSearch,
                                child: const Text('重置筛选'),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      AccountEmptyState(
                        icon: Icons.verified_user_outlined,
                        title: filtered ? '没有找到匹配的资质' : '暂无企业资质记录',
                        description: filtered
                            ? '调整搜索关键词后重试。'
                            : '新增企业主体资质后，平台审核进度会显示在这里。',
                        action: filtered
                            ? null
                            : AccountPrimaryButton(
                                label: '新增资质',
                                icon: Icons.add_rounded,
                                onPressed: () => setState(() => _adding = true),
                              ),
                      )
                    else
                      for (final (index, record) in records.indexed) ...[
                        AccountInfoRow(
                          key: ValueKey('qualification-record-${record.id}'),
                          icon: Icons.business_outlined,
                          title: record.companyName,
                          description: _qualificationDescription(record),
                          status: AccountStatusDot(
                            label: record.status,
                            color: _statusColor(record.status),
                            filled: true,
                          ),
                          onTap: () => _showQualificationDetail(record),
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

  void _resetSearch() {
    _searchController.clear();
    setState(() => _query = '');
  }

  int get _linkedApplicationCount {
    final linkedIds = <String>{};
    for (final record in widget.consoleStore.qualifications) {
      linkedIds.addAll(
        widget.consoleStore.qualificationStore
            .linksForQualification(record.id)
            .map((item) => item.appId),
      );
    }
    return linkedIds.length;
  }

  int get _linkedSubscriptionCount {
    final qualificationIds = {
      for (final record in widget.consoleStore.qualifications) record.id,
    };
    return widget.consoleStore.applications
        .where((record) => qualificationIds.contains(record.qualificationId))
        .length;
  }

  String _linkedApplicationsLabel(BusinessQualificationRecord record) {
    final links = widget.consoleStore.qualificationStore.linksForQualification(
      record.id,
    );
    if (links.isEmpty) return '暂未关联应用';
    return links.map((item) => item.appName).join('、');
  }

  String _linkedSubscriptionsLabel(BusinessQualificationRecord record) {
    return widget.consoleStore
        .applicationsForQualification(record.id)
        .map((item) => '${item.appName}（${item.status}）')
        .join('、');
  }

  String _qualificationDescription(BusinessQualificationRecord record) {
    final subscriptions = _linkedSubscriptionsLabel(record);
    final subscriptionLine = subscriptions.isEmpty
        ? ''
        : '\n订阅申请：$subscriptions';
    return '${record.registrationNumber} · '
        '${record.legalRepresentative} · '
        '${record.documentType} ${record.maskedDocumentNumber}\n'
        '有效期 ${record.validity} · ${record.note}\n'
        '关联应用：${_linkedApplicationsLabel(record)}'
        '$subscriptionLine';
  }

  void _showQualificationDetail(BusinessQualificationRecord record) {
    final links = widget.consoleStore.qualificationStore.linksForQualification(
      record.id,
    );
    final applications = widget.consoleStore.applicationsForQualification(
      record.id,
    );
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(record.companyName),
        content: SizedBox(
          width: 560,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountInfoRow(
                  icon: Icons.domain_outlined,
                  title: record.customerName,
                  description: '关联平台客户',
                ),
                AccountInfoRow(
                  icon: Icons.badge_outlined,
                  title: record.registrationNumber,
                  description:
                      '${record.legalRepresentative} · '
                      '${record.documentType} ${record.maskedDocumentNumber}',
                ),
                AccountInfoRow(
                  icon: Icons.event_available_outlined,
                  title: record.validity,
                  description: '证件有效期',
                ),
                AccountInfoRow(
                  icon: Icons.verified_outlined,
                  title: '${record.status} · 关联应用 ${links.length} 个',
                  description: record.note,
                  status: AccountStatusDot(
                    label: record.status,
                    color: _statusColor(record.status),
                    filled: true,
                  ),
                ),
                if (links.isNotEmpty) ...[
                  const SizedBox(height: RuQiSpacing.sm),
                  Text(
                    '关联客户应用',
                    style: Theme.of(dialogContext).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: RuQiSpacing.xs),
                  for (final link in links)
                    AccountInfoRow(
                      icon: Icons.apps_outlined,
                      title: link.appName,
                      description: '${link.customerName} · ${link.status}',
                    ),
                ],
                if (applications.isNotEmpty) ...[
                  const SizedBox(height: RuQiSpacing.sm),
                  Text(
                    '订阅申请',
                    style: Theme.of(dialogContext).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: RuQiSpacing.xs),
                  for (final application in applications)
                    AccountInfoRow(
                      icon: Icons.assignment_outlined,
                      title: application.appName,
                      description:
                          '${application.entryName} · '
                          '${application.status} · ${application.submittedAt}',
                    ),
                ],
              ],
            ),
          ),
        ),
        actions: [
          AccountPrimaryButton(
            label: '关闭',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  void _submitQualification(BusinessQualificationDraft draft) {
    widget.consoleStore.submitQualification(draft);
    setState(() => _adding = false);
    showAccountToast(context, '企业资质已提交审核');
  }

  bool _matchesQuery(BusinessQualificationRecord record, String query) {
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
      record.customerName,
      ...widget.consoleStore.qualificationStore
          .linksForQualification(record.id)
          .map((item) => item.appName),
      ...widget.consoleStore
          .applicationsForQualification(record.id)
          .expand(
            (item) => [
              item.appName,
              item.entryName,
              item.status,
              item.companyName,
            ],
          ),
    ].any((item) => item.toLowerCase().contains(value));
  }

  Color _statusColor(String status) {
    return switch (status) {
      '审核通过' => accountGreen,
      '审核未通过' => accountRed,
      '材料待补充' => accountOrange,
      _ => accountOrange,
    };
  }
}
