// 团队业务审批。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../../workspace_store.dart';

class ApprovalTab extends StatelessWidget {
  const ApprovalTab({
    super.key,
    required this.approvals,
    required this.onApprove,
    required this.onReject,
  });

  final List<BusinessTeamApprovalRecord> approvals;
  final ValueChanged<BusinessTeamApprovalRecord> onApprove;
  final ValueChanged<BusinessTeamApprovalRecord> onReject;

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AccountTableHeader(
            flex: [18, 14, 28, 13, 10, 17],
            labels: ['申请人', '团队', '申请说明', '提交时间', '状态', '操作'],
          ),
          if (approvals.isEmpty)
            const AccountEmptyState(
              icon: Icons.fact_check_outlined,
              title: '暂无待审批业务申请',
              description: '成员提交需要管理员确认的业务申请后会显示在这里。',
            )
          else
            for (final (index, item) in approvals.indexed)
              AccountTableRow(
                key: ValueKey('team-approval-${item.id}'),
                flex: const [18, 14, 28, 13, 10, 17],
                showDivider: index != approvals.length - 1,
                cells: [
                  Row(
                    children: [
                      AccountAvatar(label: item.applicant),
                      const SizedBox(width: RuQiSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.applicant,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              item.email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    item.teamName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item.description,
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
                    color: switch (item.status) {
                      '已同意' => accountGreen,
                      '已拒绝' => accountRed,
                      _ => accountOrange,
                    },
                    filled: true,
                  ),
                  if (item.status == '待审核')
                    Wrap(
                      spacing: RuQiSpacing.xs,
                      children: [
                        TextButton(
                          onPressed: () => onReject(item),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(context)
                                .colorScheme
                                .error,
                          ),
                          child: const Text('拒绝'),
                        ),
                        TextButton(
                          onPressed: () => onApprove(item),
                          child: const Text('同意'),
                        ),
                      ],
                    )
                  else
                    Text(
                      item.status == '已同意' ? '已加入项目' : '已关闭',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: accountMuted(context)),
                    ),
                ],
              ),
        ],
      ),
    );
  }
}
