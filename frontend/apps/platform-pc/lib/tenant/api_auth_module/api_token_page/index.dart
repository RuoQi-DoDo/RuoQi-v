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
      appBar: AppBar(title: const Text('令牌列表')),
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
  String _appFilter = '全部应用';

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
        final appNames = [
          '全部应用',
          ...{
            for (final token in _store.apiTokens)
              for (final appName in token.appNames) appName,
          },
        ];
        final tokens = _store.apiTokens
            .where(
              (item) =>
                  (_status == '全部' || item.status == _status) &&
                  (_appFilter == '全部应用' || item.appNames.contains(_appFilter)),
            )
            .toList(growable: false);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '令牌列表',
                description: '统一查看平台与租户应用的 API 访问令牌，按所属应用区分业务端密钥。',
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
                    label: '待审核',
                    value:
                        '${_store.apiTokens.where((item) => item.auditStatus == AccessCredentialAuditStatus.pending || item.auditStatus == AccessCredentialAuditStatus.supplement).length}',
                    note: '需要在令牌审核中处理',
                    highlight: _store.apiTokens.any(
                      (item) =>
                          item.auditStatus ==
                              AccessCredentialAuditStatus.pending ||
                          item.auditStatus ==
                              AccessCredentialAuditStatus.supplement,
                    ),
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
                            spacing: RuQiSpacing.sm,
                            runSpacing: RuQiSpacing.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              SizedBox(
                                width: 210,
                                child: DropdownButtonFormField<String>(
                                  key: const ValueKey('api-token-app-filter'),
                                  initialValue: _appFilter,
                                  isExpanded: true,
                                  decoration: const InputDecoration(
                                    labelText: '所属应用',
                                    isDense: true,
                                  ),
                                  items: [
                                    for (final app in appNames)
                                      DropdownMenuItem(
                                        value: app,
                                        child: Text(
                                          app,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                  ],
                                  onChanged: (value) {
                                    if (value != null) {
                                      setState(() => _appFilter = value);
                                    }
                                  },
                                ),
                              ),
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
                        flex: [15, 16, 15, 16, 10, 11, 9, 8],
                        labels: [
                          '名称',
                          '所属应用',
                          'Key',
                          '权限范围',
                          '最近使用',
                          '审核状态',
                          '状态',
                          '操作',
                        ],
                      ),
                      for (final (index, token) in tokens.indexed)
                        AccountTableRow(
                          key: ValueKey('api-token-row-${token.id}'),
                          flex: const [15, 16, 15, 16, 10, 11, 9, 8],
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
                                  '${token.localName} · '
                                  '${token.validityLabel} · ${token.createdAt}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  token.appNames.isEmpty
                                      ? '未关联应用'
                                      : token.appName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  token.ownerName,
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
                              token.lastUsedAt,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            AccountStatusDot(
                              label: token.auditStatus,
                              color: _auditColor(token.auditStatus),
                              filled: true,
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
                                if (token.auditStatus ==
                                    AccessCredentialAuditStatus.approved)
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
    final defaultValidityDays =
        _store.credentialStore.policy.defaultValidityDays;
    var validityInput = '$defaultValidityDays';
    var permanentValidity = false;
    var selectedApplicationIds = <String>{platformCredentialApplication.id};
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
                  key: const ValueKey('api-token-owner'),
                  value: ownerValue,
                  label: '归属',
                  options: const [
                    RuQiSelectOption(value: 'platform', label: '平台商业运营'),
                    RuQiSelectOption(
                      value: 'customer',
                      label: '客户租户 · 星云科技有限公司',
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setDialogState(() {
                        ownerValue = value;
                        selectedApplicationIds = {
                          ownerValue == 'customer'
                              ? consoleCredentialApplications.first.id
                              : platformCredentialApplication.id,
                        };
                      });
                    }
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                if (ownerValue == 'platform')
                  TextFormField(
                    key: const ValueKey('api-token-app'),
                    initialValue: platformCredentialApplication.name,
                    enabled: false,
                    decoration: const InputDecoration(labelText: '所属应用'),
                  )
                else
                  ConsoleApplicationSelector(
                    keyPrefix: 'api-token-app',
                    selectedIds: selectedApplicationIds,
                    onChanged: (value) {
                      setDialogState(() => selectedApplicationIds = {...value});
                    },
                  ),
                const SizedBox(height: RuQiSpacing.md),
                TextFormField(
                  key: const ValueKey('api-token-validity-days'),
                  initialValue: '$defaultValidityDays',
                  enabled: !permanentValidity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: '有效期天数',
                    suffixText: '天',
                    helperText: '可填写 1-3650 天',
                  ),
                  onChanged: (value) => validityInput = value,
                ),
                SwitchListTile(
                  key: const ValueKey('api-token-permanent'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('长期有效'),
                  subtitle: Text(
                    _store.credentialStore.policy.allowPermanentTokens
                        ? '不设置到期时间，需经平台确认'
                        : '当前令牌规则不允许长期有效',
                  ),
                  value: permanentValidity,
                  onChanged: _store.credentialStore.policy.allowPermanentTokens
                      ? (value) =>
                            setDialogState(() => permanentValidity = value)
                      : null,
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
                if (ownerValue == 'customer' &&
                    _store.credentialStore.policy.requireApplicationBinding &&
                    selectedApplicationIds.isEmpty) {
                  showAccountToast(dialogContext, '请至少选择一个所属应用');
                  return;
                }
                final parsedValidity = int.tryParse(validityInput.trim());
                if (!permanentValidity &&
                    (parsedValidity == null ||
                        parsedValidity < 1 ||
                        parsedValidity > 3650)) {
                  showAccountToast(dialogContext, '有效期请输入 1-3650 天');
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
      final applications = owner == AccessCredentialOwner.customer
          ? [
              for (final application in consoleCredentialApplications)
                if (selectedApplicationIds.contains(application.id))
                  application,
            ]
          : const [platformCredentialApplication];
      final applicationNames = [
        for (final application in applications) application.name,
      ];
      final credential = _store.createApiToken(
        name: name,
        scope: scope,
        owner: owner,
        ownerName: owner == AccessCredentialOwner.customer
            ? applicationNames.isEmpty
                  ? '星云科技有限公司'
                  : '星云科技有限公司 · ${applicationNames.join('、')}'
            : '平台商业运营',
        appIds: [for (final application in applications) application.id],
        appNames: applicationNames,
        validityDays: permanentValidity
            ? defaultValidityDays
            : int.parse(validityInput.trim()),
        permanent: permanentValidity,
      );
      showAccountToast(
        context,
        credential.auditStatus == AccessCredentialAuditStatus.pending
            ? 'Token 申请已创建，等待审核'
            : 'Token 已创建，请立即保存',
      );
      _showTokenCreated(name.trim());
    }
  }

  Color _auditColor(String status) {
    return switch (status) {
      AccessCredentialAuditStatus.approved => accountGreen,
      AccessCredentialAuditStatus.rejected => accountRed,
      AccessCredentialAuditStatus.supplement => accountOrange,
      _ => Theme.of(context).colorScheme.primary,
    };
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
