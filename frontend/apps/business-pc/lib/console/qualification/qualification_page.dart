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
                description: '管理企业主体资质、法人证件和平台审核材料。',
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
                          Text('当前账号可维护多条企业主体资质记录，审核通过后可用于应用入驻申请。'),
                        ],
                      ),
                    ),
                    AccountStatusDot(
                      label: '$approvedCount 已通过',
                      color: accountGreen,
                      filled: true,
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
                          description:
                              '${record.registrationNumber} · '
                              '${record.legalRepresentative} · '
                              '${record.documentType} '
                              '${record.maskedDocumentNumber}\n'
                              '有效期 ${record.validity} · ${record.note}',
                          status: AccountStatusDot(
                            label: record.status,
                            color: _statusColor(record.status),
                            filled: true,
                          ),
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
