// 团队 API 密钥。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';

class TeamApiKeysTab extends StatelessWidget {
  const TeamApiKeysTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const AccountTableHeader(
                flex: [24, 22, 14, 20, 20],
                labels: ['名称', 'Key ID', '状态', '最近使用', '操作'],
              ),
              AccountTableRow(
                flex: const [24, 22, 14, 20, 20],
                cells: [
                  const Text('团队服务端集成'),
                  const Text('key_team_7f31c2a8', style: RuQiTextStyles.mono),
                  const AccountStatusDot(label: '启用', filled: true),
                  const Text('今天 08:42'),
                  TextButton(
                    onPressed: () => showAccountToast(context, '已复制团队 Key ID'),
                    child: const Text('复制'),
                  ),
                ],
              ),
              AccountTableRow(
                flex: const [24, 22, 14, 20, 20],
                showDivider: false,
                cells: [
                  const Text('Webhook 验证'),
                  const Text('key_hook_1d94b6fe', style: RuQiTextStyles.mono),
                  const AccountStatusDot(label: '启用', filled: true),
                  const Text('昨天 17:38'),
                  TextButton(
                    onPressed: () => showAccountToast(context, '已复制团队 Key ID'),
                    child: const Text('复制'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: context.accountPrimary,
                size: 18,
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Text(
                  '团队 API 密钥用于服务端同步成员和项目。请勿将完整密钥写入前端或公开仓库。',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: accountMuted(context), height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
