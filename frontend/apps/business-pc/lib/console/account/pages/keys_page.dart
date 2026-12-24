// 工作区：访问密钥管理页面。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class KeysPage extends StatefulWidget {
  const KeysPage({super.key});

  @override
  State<KeysPage> createState() => _KeysPageState();
}

class _KeysPageState extends State<KeysPage> {
  final _keys = <_AccessKey>[
    _AccessKey(
      name: '团队服务端集成',
      id: 'key_7f31c2a8',
      status: '启用',
      lastUsed: '今天 08:42',
    ),
    _AccessKey(
      name: '店铺数据同步',
      id: 'key_1d94b6fe',
      status: '已禁用',
      lastUsed: '2025-02-18',
    ),
  ];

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
                if (_keys.isEmpty)
                  const AccountEmptyState(
                    icon: Icons.vpn_key_off_outlined,
                    title: '暂无访问密钥',
                    description: '创建密钥后即可用于服务端接口和第三方集成。',
                  )
                else
                  for (final (index, key) in _keys.indexed)
                    AccountTableRow(
                      flex: const [24, 22, 16, 18, 20],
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
                          color: key.status == '启用'
                              ? accountGreen
                              : accountOrange,
                          filled: true,
                        ),
                        Text(key.lastUsed),
                        PopupMenuButton<String>(
                          tooltip: '密钥操作',
                          icon: const Icon(Icons.more_horiz_rounded, size: 18),
                          onSelected: (value) {
                            if (value == 'copy') {
                              showAccountToast(context, 'Key ID 已复制');
                            } else if (value == 'toggle') {
                              _toggleKey(key);
                            } else if (value == 'revoke') {
                              _revokeKey(context, key);
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                              value: 'copy',
                              child: Text('复制 Key ID'),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text('启用 / 禁用'),
                            ),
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

  Future<void> _createKey(BuildContext context) async {
    var keyName = '';
    final createdName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('创建密钥'),
        content: SizedBox(
          width: 460,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RuQiTextField(
                key: const ValueKey('account-api-key-name'),
                label: '密钥名称',
                isRequired: true,
                hintText: '例如：生产环境同步',
                onChanged: (value) => keyName = value,
              ),
              const SizedBox(height: RuQiSpacing.md),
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
    final id = 'key_${(_keys.length + 1).toRadixString(16).padLeft(8, '0')}';
    setState(() {
      _keys.insert(
        0,
        _AccessKey(name: createdName, id: id, status: '启用', lastUsed: '尚未使用'),
      );
    });
    _showNewKey(context, createdName);
  }

  void _showNewKey(BuildContext context, String name) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$name 创建成功'),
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

  void _toggleKey(_AccessKey key) {
    setState(() {
      key.status = key.status == '启用' ? '已禁用' : '启用';
    });
    showAccountToast(context, key.status == '启用' ? '密钥已启用' : '密钥已禁用');
  }

  Future<void> _revokeKey(BuildContext context, _AccessKey key) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '撤销密钥',
      message: '撤销后使用该密钥的集成会立即失效。',
      confirmLabel: '撤销',
      danger: true,
    );
    if (!confirmed || !mounted || !context.mounted) return;
    setState(() => _keys.remove(key));
    showAccountToast(context, '密钥已撤销');
  }
}

class _AccessKey {
  _AccessKey({
    required this.name,
    required this.id,
    required this.status,
    required this.lastUsed,
  });

  final String name;
  final String id;
  String status;
  final String lastUsed;
}
