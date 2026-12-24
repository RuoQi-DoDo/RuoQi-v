// 团队加入申请列表。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../../workspace_store.dart';

class TeamApplicationsTab extends StatefulWidget {
  const TeamApplicationsTab({
    super.key,
    required this.applications,
    required this.onApprove,
    required this.onReject,
  });

  final List<BusinessTeamApplicationRecord> applications;
  final ValueChanged<BusinessTeamApplicationRecord> onApprove;
  final ValueChanged<BusinessTeamApplicationRecord> onReject;

  @override
  State<TeamApplicationsTab> createState() => _TeamApplicationsTabState();
}

class _TeamApplicationsTabState extends State<TeamApplicationsTab> {
  String _status = '全部';

  @override
  Widget build(BuildContext context) {
    final records = widget.applications
        .where((item) => _status == '全部' || item.status == _status)
        .toList(growable: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: RuQiSpacing.xs,
          runSpacing: RuQiSpacing.xs,
          children: [
            for (final status in const ['全部', '待审核', '已同意', '已拒绝'])
              ChoiceChip(
                label: Text(status),
                selected: _status == status,
                onSelected: (_) => setState(() => _status = status),
              ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const AccountTableHeader(
                flex: [20, 13, 27, 14, 10, 16],
                labels: ['申请账号', '申请类型', '申请说明', '提交时间', '状态', '操作'],
              ),
              if (records.isEmpty)
                const AccountEmptyState(
                  icon: Icons.assignment_outlined,
                  title: '暂无符合条件的团队申请',
                  description: '切换状态筛选后重试。',
                )
              else
                for (final (index, item) in records.indexed)
                  AccountTableRow(
                    key: ValueKey('team-application-${item.id}'),
                    flex: const [20, 13, 27, 14, 10, 16],
                    showDivider: index != records.length - 1,
                    cells: [
                      Row(
                        children: [
                          AccountAvatar(label: item.applicant),
                          const SizedBox(width: RuQiSpacing.sm),
                          Expanded(
                            child: Text(
                              item.applicant,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      Text(item.type),
                      Text(
                        item.note,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        item.submittedAt,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      AccountStatusDot(
                        label: item.status,
                        color: _statusColor(context, item.status),
                        filled: true,
                      ),
                      if (item.status == '待审核')
                        Wrap(
                          spacing: RuQiSpacing.xs,
                          children: [
                            TextButton(
                              onPressed: () => widget.onReject(item),
                              style: TextButton.styleFrom(
                                foregroundColor: Theme.of(context)
                                    .colorScheme
                                    .error,
                              ),
                              child: const Text('拒绝'),
                            ),
                            TextButton(
                              onPressed: () => widget.onApprove(item),
                              child: const Text('同意'),
                            ),
                          ],
                        )
                      else
                        Text(
                          item.status == '已同意' ? '已加入团队' : '可重新申请',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: accountMuted(context)),
                        ),
                    ],
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Color _statusColor(BuildContext context, String status) {
    return switch (status) {
      '已同意' => accountGreen,
      '已拒绝' => accountRed,
      _ => accountOrange,
    };
  }
}
