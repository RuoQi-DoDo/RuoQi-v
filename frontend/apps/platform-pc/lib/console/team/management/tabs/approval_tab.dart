// 团队业务审批。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';

class ApprovalTab extends StatelessWidget {
  const ApprovalTab({
    super.key,
    required this.onApprove,
    required this.onReject,
  });

  final VoidCallback onApprove;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AccountTableHeader(
            flex: [28, 20, 22, 14, 16],
            labels: ['申请人', '团队', '申请说明', '提交时间', '操作'],
          ),
          AccountTableRow(
            flex: const [28, 20, 22, 14, 16],
            showDivider: false,
            cells: [
              const Row(
                children: [
                  AccountAvatar(label: '陈'),
                  SizedBox(width: RuQiSpacing.sm),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('陈晓'),
                      Text(
                        'chenxiao@example.com',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              const Text('苏州团队'),
              const Text('负责跨境店铺运营，申请加入项目协作。'),
              Text(
                '2025-03-04\n09:26',
                style: Theme.of(context).textTheme.bodySmall,
              ),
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
                  TextButton(
                    onPressed: onApprove,
                    style: TextButton.styleFrom(
                      foregroundColor: context.accountPrimary,
                    ),
                    child: const Text('同意'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
