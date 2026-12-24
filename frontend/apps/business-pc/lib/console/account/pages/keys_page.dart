// 工作区：访问密钥管理页面。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../account_widgets.dart';

class KeysPage extends StatefulWidget {
  const KeysPage({super.key, this.credentialStore});

  final AccessCredentialStore? credentialStore;

  @override
  State<KeysPage> createState() => _KeysPageState();
}

class _KeysPageState extends State<KeysPage> {
  late AccessCredentialStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.credentialStore ?? AccessCredentialStore.shared;
  }

  @override
  void didUpdateWidget(covariant KeysPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.credentialStore != widget.credentialStore) {
      _store = widget.credentialStore ?? AccessCredentialStore.shared;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final keys = _store.forOwner(AccessCredentialOwner.customer);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '密钥',
                description: '管理与商业运营 API 令牌同源的访问凭证；权限范围和状态会同步到平台。',
                actions: [
                  AccountPrimaryButton(
                    label: '创建密钥',
                    icon: Icons.add_rounded,
                    onPressed: _createKey,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    const AccountTableHeader(
                      flex: [20, 16, 18, 12, 16, 18],
                      labels: ['名称', 'Key ID', '权限范围', '状态', '最近使用', '操作'],
                    ),
                    if (keys.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.vpn_key_off_outlined,
                        title: '暂无访问密钥',
                        description: '创建密钥后即可用于服务端接口和第三方集成。',
                      )
                    else
                      for (final (index, key) in keys.indexed)
                        AccountTableRow(
                          key: ValueKey('customer-key-${key.id}'),
                          flex: const [20, 16, 18, 12, 16, 18],
                          showDivider: index != keys.length - 1,
                          cells: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  key.localName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '平台令牌：${key.name}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Text(
                              key.accessKeyId,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RuQiTextStyles.mono,
                            ),
                            Text(
                              key.scope,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AccountStatusDot(
                              label: key.status,
                              color: key.enabled ? accountGreen : accountOrange,
                              filled: true,
                            ),
                            Text(
                              key.lastUsedAt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            PopupMenuButton<String>(
                              tooltip: '密钥操作',
                              icon: const Icon(
                                Icons.more_horiz_rounded,
                                size: 18,
                              ),
                              onSelected: (value) {
                                if (value == 'copy') {
                                  showAccountToast(
                                    context,
                                    'Key ID ${key.accessKeyId} 已复制',
                                  );
                                } else if (value == 'toggle') {
                                  _toggleKey(key);
                                } else if (value == 'revoke') {
                                  _revokeKey(key);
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
                                PopupMenuItem(
                                  value: 'revoke',
                                  child: Text('撤销密钥'),
                                ),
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
                      Icons.hub_outlined,
                      color: context.accountPrimary,
                      size: 19,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Text(
                        '密钥与平台“API 令牌”属于同一套访问凭证。平台修改权限范围、'
                        '启停状态或撤销凭证后，客户侧会同步体现。完整密钥只在创建时展示一次。',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: accountMuted(context),
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _createKey() async {
    var keyName = '';
    var scope = '客户与订阅读写';
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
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
                RuQiSelectField<String>(
                  value: scope,
                  label: '权限范围',
                  options: const [
                    RuQiSelectOption(value: '客户与订阅只读', label: '客户与订阅只读'),
                    RuQiSelectOption(value: '客户与订阅读写', label: '客户与订阅读写'),
                    RuQiSelectOption(value: '客户数据读取', label: '客户数据读取'),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => scope = value);
                  },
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
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            AccountPrimaryButton(
              label: '创建',
              onPressed: () {
                if (keyName.trim().isEmpty) {
                  showAccountToast(dialogContext, '密钥名称不能为空');
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
            ),
          ],
        ),
      ),
    );
    if (created != true || !mounted) return;
    final credential = _store.create(
      name: keyName,
      localName: keyName,
      scope: scope,
      owner: AccessCredentialOwner.customer,
      ownerName: '星云科技有限公司 · AmieMall',
    );
    showAccountToast(context, '密钥已创建并同步到平台 API 令牌');
    _showNewKey(credential.localName);
  }

  void _showNewKey(String name) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$name 创建成功'),
        content: const SizedBox(
          width: 520,
          child: SelectableText(
            'rkp_live_demo-api-key-not-for-production',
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

  void _toggleKey(AccessCredential key) {
    _store.toggle(key.id);
    showAccountToast(context, key.enabled ? '密钥已启用' : '密钥已禁用');
  }

  Future<void> _revokeKey(AccessCredential key) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '撤销密钥',
      message: '撤销后使用 ${key.accessKeyId} 的集成会立即失效，平台侧令牌也会同步移除。',
      confirmLabel: '撤销',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    _store.revoke(key.id);
    showAccountToast(context, '密钥已撤销并同步到平台');
  }
}
