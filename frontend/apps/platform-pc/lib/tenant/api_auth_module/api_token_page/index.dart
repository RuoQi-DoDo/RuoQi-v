import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

/// API Token（运营后台）——管理商业运营开放接口访问令牌。
class ApiTokenPage extends StatelessWidget {
  const ApiTokenPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('API Token')),
      body: ApiTokenBody(store: store),
    );
  }
}

/// API Token 正文（供运营后台对话框右侧内容区内嵌展示）。
class ApiTokenBody extends StatefulWidget {
  const ApiTokenBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<ApiTokenBody> createState() => _ApiTokenBodyState();
}

class _ApiTokenBodyState extends State<ApiTokenBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  String _status = '全部';

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
  }

  @override
  void didUpdateWidget(covariant ApiTokenBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
    }
  }

  @override
  void dispose() {
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final tokens = _store.apiTokens
            .where((item) => _status == '全部' || item.status == _status)
            .toList(growable: false);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: 'API 令牌',
                description: '统一管理平台与客户团队共用的 API 访问凭证，客户侧“密钥”页面使用同一套数据。',
                actions: [
                  AccountPrimaryButton(
                    label: '新建 Token',
                    icon: Icons.add_rounded,
                    onPressed: _createToken,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: 'Token 总数',
                    value: '${_store.apiTokens.length}',
                    note: '平台与客户团队的全部访问凭证',
                  ),
                  ReviewMetricCard(
                    label: '客户侧密钥',
                    value:
                        '${_store.apiTokens.where((item) => item.owner == AccessCredentialOwner.customer).length}',
                    note: '同步展示在 business-pc 密钥页',
                    highlight: true,
                  ),
                  ReviewMetricCard(
                    label: '启用中',
                    value:
                        '${_store.apiTokens.where((item) => item.enabled).length}',
                    note: '可访问开放接口',
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(RuQiSpacing.lg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AccountSectionTitle(
                            title: '访问令牌',
                            description:
                                '筛选结果 ${tokens.length} 条 · 共 '
                                '${_store.apiTokens.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const ['全部', '启用', '已禁用'])
                                ChoiceChip(
                                  label: Text(status),
                                  selected: _status == status,
                                  onSelected: (_) =>
                                      setState(() => _status = status),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (tokens.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.key_off_outlined,
                        title: '暂无符合条件的 API Token',
                        description: '切换状态筛选或新建一个访问令牌。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [16, 18, 20, 14, 10, 14, 8],
                        labels: [
                          '名称',
                          'Key',
                          '权限范围',
                          '创建时间',
                          '最近使用',
                          '状态',
                          '操作',
                        ],
                      ),
                      for (final (index, token) in tokens.indexed)
                        AccountTableRow(
                          key: ValueKey('api-token-row-${token.id}'),
                          flex: const [16, 18, 20, 14, 10, 14, 8],
                          showDivider: index != tokens.length - 1,
                          cells: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  token.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${token.ownerName} · ${token.localName}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Text(
                              token.maskedToken,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RuQiTextStyles.mono,
                            ),
                            Text(
                              token.scope,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              token.createdAt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              token.lastUsedAt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AccountStatusDot(
                              label: token.status,
                              color: token.status == '启用'
                                  ? accountGreen
                                  : accountOrange,
                              filled: true,
                            ),
                            RuQiRowActionsMenu(
                              semanticsLabel: 'Token 操作',
                              actions: [
                                RuQiRowAction(
                                  token.status == '启用' ? '禁用' : '启用',
                                  () => _toggle(token),
                                ),
                                RuQiRowAction('删除', () => _delete(token)),
                              ],
                            ),
                          ],
                        ),
                    ],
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
                      size: 19,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Text(
                        'Token 与客户侧“密钥”属于同一套访问凭证，状态和权限变更会双向同步。'
                        '完整 Token 只在创建时展示一次，请存放在服务端密钥管理系统中，'
                        '不要写入前端代码或提交到版本仓库。',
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

  Future<void> _createToken() async {
    var name = '';
    var scope = '客户与订阅只读';
    var ownerValue = 'platform';
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('新建 Token'),
          content: SizedBox(
            width: 480,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RuQiTextField(
                  key: const ValueKey('api-token-name'),
                  label: '名称',
                  isRequired: true,
                  hintText: '例如：客户同步服务',
                  onChanged: (value) => name = value,
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<String>(
                  value: scope,
                  label: '权限范围',
                  options: const [
                    RuQiSelectOption(value: '客户与订阅只读', label: '客户与订阅只读'),
                    RuQiSelectOption(value: '客户与订阅读写', label: '客户与订阅读写'),
                    RuQiSelectOption(value: '全量运营权限', label: '全量运营权限'),
                  ],
                  onChanged: (value) {
                    if (value != null) setDialogState(() => scope = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<String>(
                  value: ownerValue,
                  label: '归属',
                  options: const [
                    RuQiSelectOption(value: 'platform', label: '平台商业运营'),
                    RuQiSelectOption(
                      value: 'customer',
                      label: '客户团队 · 星云科技有限公司 · AmieMall',
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() => ownerValue = value);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () {
                if (name.trim().isEmpty) {
                  showAccountToast(dialogContext, '请填写 Token 名称');
                  return;
                }
                Navigator.of(dialogContext).pop(true);
              },
              child: const Text('创建'),
            ),
          ],
        ),
      ),
    );
    if (created == true && mounted) {
      final owner = ownerValue == 'customer'
          ? AccessCredentialOwner.customer
          : AccessCredentialOwner.platform;
      _store.createApiToken(
        name: name,
        scope: scope,
        owner: owner,
        ownerName: owner == AccessCredentialOwner.customer
            ? '星云科技有限公司 · AmieMall'
            : '平台商业运营',
      );
      showAccountToast(context, 'Token 已创建，请立即保存');
      _showTokenCreated(name.trim());
    }
  }

  void _showTokenCreated(String name) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Token 创建成功'),
        content: SizedBox(
          width: 520,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: RuQiSpacing.sm),
              Container(
                padding: const EdgeInsets.all(RuQiSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(dialogContext)
                      .colorScheme
                      .surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const SelectableText(
                  'rkp_live_7f31c2a8e6d54b90a3f0b7c2d8e1f4a6',
                  style: RuQiTextStyles.mono,
                ),
              ),
              const SizedBox(height: RuQiSpacing.sm),
              Text(
                '完整 Token 不会再次展示。',
                style: Theme.of(dialogContext).textTheme.bodySmall
                    ?.copyWith(color: accountMuted(dialogContext)),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('我已保存'),
          ),
        ],
      ),
    );
  }

  Future<void> _toggle(AccessCredential token) async {
    final disabling = token.status == '启用';
    final confirmed = await showAccountConfirmDialog(
      context,
      title: disabling ? '禁用 Token' : '启用 Token',
      message: disabling
          ? '禁用后使用 ${token.maskedToken} 的集成请求将立即失败。'
          : '启用后该 Token 可以重新调用开放接口。',
      confirmLabel: disabling ? '禁用' : '启用',
      danger: disabling,
    );
    if (!confirmed || !mounted) return;
    _store.toggleApiToken(token.id);
    showAccountToast(context, disabling ? 'Token 已禁用' : 'Token 已启用');
  }

  Future<void> _delete(AccessCredential token) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '删除 Token',
      message: '确定删除 ${token.name}（${token.maskedToken}）吗？此操作不可撤销。',
      confirmLabel: '删除',
      danger: true,
    );
    if (!confirmed || !mounted) return;
    _store.deleteApiToken(token.id);
    showAccountToast(context, 'Token 已删除');
  }
}
