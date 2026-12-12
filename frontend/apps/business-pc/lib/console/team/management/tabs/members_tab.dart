// 团队成员管理。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';
import '../../models/team_models.dart';

class MembersTab extends StatefulWidget {
  const MembersTab({
    super.key,
    required this.members,
    required this.onInvite,
    required this.onEdit,
    required this.onRemove,
    required this.onRotateKey,
    required this.onJoinRequest,
  });

  final List<TeamMember> members;
  final VoidCallback onInvite;
  final ValueChanged<TeamMember> onEdit;
  final ValueChanged<TeamMember> onRemove;
  final VoidCallback onRotateKey;
  final VoidCallback onJoinRequest;

  @override
  State<MembersTab> createState() => MembersTabState();
}

class MembersTabState extends State<MembersTab> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final members = widget.members
        .where(
          (member) =>
              query.isEmpty ||
              member.name.toLowerCase().contains(query) ||
              member.email.toLowerCase().contains(query) ||
              member.role.toLowerCase().contains(query),
        )
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AccountSearch(
              labelText: '成员',
              hintText: '搜索成员姓名、邮箱或角色',
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              width: 300,
            ),
            const Spacer(),
            TextButton(
              onPressed: widget.onJoinRequest,
              child: const Text('加入申请'),
            ),
            const SizedBox(width: RuQiSpacing.xs),
            AccountPrimaryButton(
              label: '邀请成员',
              icon: Icons.person_add_alt_1_rounded,
              onPressed: widget.onInvite,
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const AccountTableHeader(
                flex: [26, 28, 16, 14, 16],
                labels: ['成员', '邮箱', '团队角色', '参与项目', '操作'],
              ),
              if (members.isEmpty)
                const AccountEmptyState(
                  icon: Icons.person_search_outlined,
                  title: '没有匹配的成员',
                  description: '换一个关键词，或邀请新的成员加入团队。',
                )
              else
                for (final (index, member) in members.indexed)
                  AccountTableRow(
                    flex: const [26, 28, 16, 14, 16],
                    showDivider: index != members.length - 1,
                    cells: [
                      Row(
                        children: [
                          AccountAvatar(label: member.name, size: 30),
                          const SizedBox(width: RuQiSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(member.name),
                                Text(
                                  member.status,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(
                                        color: member.status == '活跃'
                                            ? accountGreen
                                            : accountOrange,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Text(member.email, overflow: TextOverflow.ellipsis),
                      Text(member.role),
                      Text('${member.projectCount} 个'),
                      PopupMenuButton<String>(
                        tooltip: '成员操作',
                        icon: const Icon(Icons.more_horiz_rounded, size: 18),
                        onSelected: (value) {
                          if (value == 'edit') widget.onEdit(member);
                          if (value == 'remove') widget.onRemove(member);
                          if (value == 'project') {
                            showAccountToast(
                              context,
                              '正在调整 ${member.name} 的参与项目',
                            );
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('编辑成员信息')),
                          PopupMenuItem(
                            value: 'project',
                            child: Text('设置参与项目'),
                          ),
                          PopupMenuItem(value: 'remove', child: Text('移除成员')),
                        ],
                      ),
                    ],
                  ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountSectionTitle(
                title: '团队密钥',
                description: '用于服务端接口鉴权和团队级集成。',
                trailing: AccountOutlineButton(
                  label: '轮换密钥',
                  onPressed: widget.onRotateKey,
                ),
              ),
              const SizedBox(height: RuQiSpacing.md),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: RuQiSpacing.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        'team_sk_••••••••••••••••••••••••••••8N',
                        style: RuQiTextStyles.mono,
                      ),
                    ),
                    AccountStatusDot(label: '最近轮换 12 天前'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
