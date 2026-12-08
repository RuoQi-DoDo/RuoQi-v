// 工作区：访问密钥管理页面。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class KeysPage extends StatelessWidget {
  const KeysPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '密钥',
            description: '管理用于开放接口和团队集成的访问密钥。',
            actions: [
              AccountPrimaryButton(
                label: '创建密钥',
                icon: Icons.add_rounded,
                onPressed: () => _createKey(context),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                const AccountTableHeader(
                  flex: [24, 22, 16, 18, 20],
                  labels: ['名称', 'Key ID', '状态', '最近使用', '操作'],
                ),
                AccountTableRow(
                  flex: const [24, 22, 16, 18, 20],
                  cells: [
                    const Text('团队服务端集成'),
                    const Text('key_7f31c2a8', style: RuQiTextStyles.mono),
                    const AccountStatusDot(label: '启用', filled: true),
                    const Text('今天 08:42'),
                    _KeyActions(onRevoke: () => _revokeKey(context)),
                  ],
                ),
                AccountTableRow(
                  flex: const [24, 22, 16, 18, 20],
                  showDivider: false,
                  cells: [
                    const Text('店铺数据同步'),
                    const Text('key_1d94b6fe', style: RuQiTextStyles.mono),
                    const AccountStatusDot(
                      label: '已禁用',
                      color: accountOrange,
                      filled: true,
                    ),
                    const Text('2025-02-18'),
                    _KeyActions(onRevoke: () => _revokeKey(context)),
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
                  Icons.security_outlined,
                  color: context.accountPrimary,
                  size: 19,
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Expanded(
                  child: Text(
                    '密钥只在创建时完整展示一次。请存放在服务端密钥管理系统中，'
                    '不要写入前端代码或提交到版本仓库。',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: accountMuted(context), height: 1.6),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _createKey(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('创建密钥'),
        content: const SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: '密钥名称',
                  hintText: '例如：生产环境同步',
                ),
              ),
              SizedBox(height: RuQiSpacing.md),
              Align(alignment: Alignment.centerLeft, child: Text('有效期：90 天')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('取消'),
          ),
          AccountPrimaryButton(
            label: '创建',
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _showNewKey(context);
            },
          ),
        ],
      ),
    );
  }

  void _showNewKey(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('密钥创建成功'),
        content: const SizedBox(
          width: 520,
          child: SelectableText(
            'demo-api-key-not-for-production',
            style: RuQiTextStyles.mono,
          ),
        ),
        actions: [
          AccountPrimaryButton(
            label: '我已保存',
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
      ),
    );
  }

  Future<void> _revokeKey(BuildContext context) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '撤销密钥',
      message: '撤销后使用该密钥的集成会立即失效。',
      confirmLabel: '撤销',
      danger: true,
    );
    if (confirmed && context.mounted) showAccountToast(context, '密钥已撤销');
  }
}

class _KeyActions extends StatelessWidget {
  const _KeyActions({required this.onRevoke});

  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: '密钥操作',
      icon: const Icon(Icons.more_horiz_rounded, size: 18),
      onSelected: (value) {
        if (value == 'copy') showAccountToast(context, 'Key ID 已复制');
        if (value == 'revoke') onRevoke();
      },
      itemBuilder: (_) => const [
        PopupMenuItem(value: 'copy', child: Text('复制 Key ID')),
        PopupMenuItem(value: 'revoke', child: Text('撤销密钥')),
      ],
    );
  }
}
