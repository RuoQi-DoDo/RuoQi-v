// 工作台：申请记录子视图。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../../workspace_store.dart';

/// 直接占用控制台右侧内容区，左侧导航保持可见。
class ApplicationRecordsView extends StatelessWidget {
  const ApplicationRecordsView({
    super.key,
    required this.records,
    required this.onBack,
  });

  final List<BusinessApplicationRecord> records;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                tooltip: '返回工作台',
                onPressed: onBack,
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
            child: AccountPanel(
              padding: EdgeInsets.zero,
              child: records.isEmpty
                  ? const AccountEmptyState(
                      icon: Icons.assignment_outlined,
                      title: '暂无申请记录',
                      description: '从应用市场提交入驻申请后，审核进度会显示在这里。',
                    )
                  : Column(
                      children: [
                        for (final (index, record) in records.indexed) ...[
                          AccountInfoRow(
                            icon: _statusIcon(record.status),
                            title: '${record.appName} · ${record.entryName}',
                            description:
                                '${record.companyName} · '
                                '${record.cooperationIdentity} · '
                                '${record.submittedAt}',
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
          ),
        ),
      ],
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
