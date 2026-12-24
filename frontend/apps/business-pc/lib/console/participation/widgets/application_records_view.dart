// 我的订阅：申请记录子视图。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../../workspace_store.dart';

/// 直接占用控制台右侧内容区，左侧导航保持可见。
class ApplicationRecordsView extends StatefulWidget {
  const ApplicationRecordsView({
    super.key,
    required this.records,
    required this.onBack,
  });

  final List<BusinessApplicationRecord> records;
  final VoidCallback onBack;

  @override
  State<ApplicationRecordsView> createState() => _ApplicationRecordsViewState();
}

class _ApplicationRecordsViewState extends State<ApplicationRecordsView> {
  final _searchController = TextEditingController();
  String _query = '';
  String _status = '全部';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BusinessApplicationRecord> get _records {
    final query = _query.trim().toLowerCase();
    return widget.records
        .where(
          (record) =>
              (_status == '全部' || record.status == _status) &&
              (query.isEmpty ||
                  [
                    record.id,
                    record.appName,
                    record.entryName,
                    record.companyName,
                    record.contactName,
                    record.contactEmail,
                    record.status,
                  ].any((item) => item.toLowerCase().contains(query))),
        )
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final records = _records;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(
            RuQiSpacing.sm,
            RuQiSpacing.sm,
            RuQiSpacing.lg,
            RuQiSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            border: Border(
              bottom: BorderSide(color: theme.colorScheme.outlineVariant),
            ),
          ),
          child: Row(
            children: [
              IconButton(
                key: const ValueKey('application-records-back'),
                tooltip: '返回我的订阅',
                onPressed: widget.onBack,
                icon: const Icon(Icons.arrow_back_rounded, size: 20),
              ),
              const SizedBox(width: RuQiSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '申请记录',
                      style: zh(
                        theme.textTheme.titleLarge!.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '查看已提交的项目与应用申请审核进度。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: accountMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountPanel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      RuQiSearchField(
                        key: const ValueKey('application-records-search'),
                        hintText: '搜索应用、申请名称、企业或联系人',
                        controller: _searchController,
                        onChanged: (value) =>
                            setState(() => _query = value.trim()),
                      ),
                      const SizedBox(height: RuQiSpacing.sm),
                      Wrap(
                        spacing: RuQiSpacing.xs,
                        runSpacing: RuQiSpacing.xs,
                        children: [
                          for (final filter in const [
                            ('全部', '全部'),
                            ('待审核', '待处理'),
                            ('材料待补充', '待补材料'),
                            ('审核通过', '已通过'),
                            ('审核未通过', '未通过'),
                          ])
                            ChoiceChip(
                              label: Text(filter.$2),
                              selected: _status == filter.$1,
                              onSelected: (_) =>
                                  setState(() => _status = filter.$1),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                AccountPanel(
                  padding: EdgeInsets.zero,
                  child: records.isEmpty
                      ? const AccountEmptyState(
                          icon: Icons.assignment_outlined,
                          title: '暂无申请记录',
                          description: '从应用市场提交订阅申请后，审核进度会显示在这里。',
                        )
                      : Column(
                          children: [
                            for (final (index, record) in records.indexed) ...[
                              AccountInfoRow(
                                key: ValueKey(
                                  'application-record-${record.id}',
                                ),
                                icon: _statusIcon(record.status),
                                title:
                                    '${record.appName} · ${record.entryName}',
                                description:
                                    '${record.companyName} · '
                                    '${record.cooperationIdentity} · '
                                    '${record.submittedAt}',
                                status: AccountStatusDot(
                                  label: record.status,
                                  color: _statusColor(record.status),
                                  filled: true,
                                ),
                                onTap: () => _showDetail(context, record),
                              ),
                              if (index != records.length - 1)
                                const Divider(height: 1),
                            ],
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showDetail(BuildContext context, BusinessApplicationRecord record) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${record.appName} 申请详情'),
        content: SizedBox(
          width: 540,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountInfoRow(
                  icon: Icons.tag_outlined,
                  title: record.id,
                  description: record.entryName,
                ),
                AccountInfoRow(
                  icon: Icons.business_outlined,
                  title: record.companyName,
                  description: record.registrationNumber,
                ),
                AccountInfoRow(
                  icon: Icons.person_outline_rounded,
                  title: record.contactName,
                  description:
                      '${record.contactEmail} · ${record.contactPhone}',
                ),
                for (final field in record.appFields.entries)
                  AccountInfoRow(
                    icon: Icons.info_outline_rounded,
                    title: field.key,
                    description: field.value,
                  ),
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  '审核说明：${record.note}',
                  style: Theme.of(dialogContext).textTheme.bodySmall?.copyWith(
                    color: accountMuted(dialogContext),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          AccountPrimaryButton(
            label: '知道了',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  IconData _statusIcon(String status) {
    return switch (status) {
      '审核通过' => Icons.check_circle_outline_rounded,
      '审核未通过' => Icons.error_outline_rounded,
      '材料待补充' => Icons.upload_file_outlined,
      _ => Icons.hourglass_top_rounded,
    };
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
