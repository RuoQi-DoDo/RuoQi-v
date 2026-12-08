// 团队加入申请列表。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../data/team_fixtures.dart';

class TeamApplicationsTab extends StatelessWidget {
  const TeamApplicationsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          const AccountTableHeader(
            flex: [26, 20, 24, 16, 14],
            labels: ['申请账号', '申请类型', '申请说明', '提交时间', '状态'],
          ),
          for (final (index, item) in teamApplications.indexed)
            AccountTableRow(
              flex: const [26, 20, 24, 16, 14],
              showDivider: index != teamApplications.length - 1,
              cells: [
                Row(
                  children: [
                    AccountAvatar(label: item.$1),
                    const SizedBox(width: RuQiSpacing.sm),
                    Text(item.$1),
                  ],
                ),
                Text(item.$2),
                Text(item.$3),
                Text(item.$4),
                AccountStatusDot(label: item.$5, color: accountOrange),
              ],
            ),
        ],
      ),
    );
  }
}
