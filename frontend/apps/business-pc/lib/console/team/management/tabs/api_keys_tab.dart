// 团队 API 密钥。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../account_widgets.dart';

class TeamApiKeysTab extends StatefulWidget {
  const TeamApiKeysTab({super.key});

  @override
  State<TeamApiKeysTab> createState() => _TeamApiKeysTabState();
}

class _TeamApiKeysTabState extends State<TeamApiKeysTab> {
  final _keys = <_TeamApiKey>[
    _TeamApiKey(
      id: 'key_team_7f31c2a8',
      name: '团队服务端集成',
      status: '启用',
      lastUsed: '今天 08:42',
    ),
    _TeamApiKey(
      id: 'key_hook_1d94b6fe',
      name: 'Webhook 验证',
      status: '启用',
      lastUsed: '昨天 17:38',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '团队服务端接口和第三方集成的访问密钥。',
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: accountMuted(context)),
              ),
            ),
            AccountPrimaryButton(
              label: '创建密钥',
              icon: Icons.add_rounded,
              onPressed: () => _createKey(context),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              const AccountTableHeader(
                flex: [24, 24, 14, 18, 20],
                labels: ['名称', 'Key ID', '状态', '最近使用', '操作'],
              ),
              for (final (index, key) in _keys.indexed)
                AccountTableRow(
                  flex: const [24, 24, 14, 18, 20],
                  showDivider: index != _keys.length - 1,
                  cells: [
                    Text(
                      key.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      key.id,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: RuQiTextStyles.mono,
                    ),
                    AccountStatusDot(
                      label: key.status,
                      color: key.status == '启用' ? accountGreen : accountOrange,
                      filled: true,
                    ),
                    Text(key.lastUsed),
                    PopupMenuButton<String>(
                      tooltip: '密钥操作',
                      icon: const Icon(Icons.more_horiz_rounded, size: 18),
                      onSelected: (action) {
                        if (action == 'copy') {
                          showAccountToast(context, '已复制 ${key.id}');
                        } else if (action == 'toggle') {
                          _toggleKey(key);
                        } else if (action == 'revoke') {
                          _revokeKey(context, key);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'copy', child: Text('复制 Key ID')),
                        PopupMenuItem(value: 'toggle', child: Text('启用 / 禁用')),
                        PopupMenuItem(value: 'revoke', child: Text('撤销密钥')),
                      ],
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

  Future<void> _createKey(BuildContext context) async {
    var keyName = '';
    final createdName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('创建团队密钥'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RuQiTextField(
                key: const ValueKey('team-api-key-name'),
                label: '密钥名称',
                isRequired: true,
                hintText: '例如：生产环境同步',
                onChanged: (value) => keyName = value,
              ),
              const SizedBox(height: RuQiSpacing.sm),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text('有效期：90 天'),
              ),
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
              final value = keyName.trim();
              if (value.isEmpty) {
                showAccountToast(dialogContext, '密钥名称不能为空');
                return;
              }
              Navigator.of(dialogContext).pop(value);
            },
          ),
        ],
      ),
    );
    if (createdName == null || !mounted || !context.mounted) return;
    final id =
        'key_team_${(_keys.length + 1).toRadixString(16).padLeft(8, '0')}';
    setState(() {
      _keys.insert(
        0,
        _TeamApiKey(id: id, name: createdName, status: '启用', lastUsed: '尚未使用'),
      );
    });
    _showSecret(context, createdName);
  }

  void _showSecret(BuildContext context, String name) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$name 创建成功'),
        content: const SizedBox(
          width: 520,
          child: SelectableText(
            'team_sk_5f8b3d2a7c0e4b1f9d84a6c2e3107f62',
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

  void _toggleKey(_TeamApiKey key) {
    setState(() {
      key.status = key.status == '启用' ? '已禁用' : '启用';
    });
    showAccountToast(context, key.status == '启用' ? '密钥已启用' : '密钥已禁用');
  }

  Future<void> _revokeKey(BuildContext context, _TeamApiKey key) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '撤销密钥',
      message: '撤销后使用 ${key.id} 的集成会立即失效，此操作不可恢复。',
      confirmLabel: '撤销',
      danger: true,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    setState(() => _keys.remove(key));
    showAccountToast(context, '密钥已撤销');
  }
}

class _TeamApiKey {
  _TeamApiKey({
    required this.id,
    required this.name,
    required this.status,
    required this.lastUsed,
  });

  final String id;
  final String name;
  String status;
  final String lastUsed;
}
