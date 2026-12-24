import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../../console/review/widgets/review_widgets.dart';
import '../../operations_store.dart';

const _auditStatusFilters = [
  '全部',
  AccessCredentialAuditStatus.pending,
  AccessCredentialAuditStatus.supplement,
  AccessCredentialAuditStatus.approved,
  AccessCredentialAuditStatus.rejected,
];

/// 令牌审核（运营后台）——审核租户应用提交的 API 访问令牌申请。
class TokenAuditPage extends StatelessWidget {
  const TokenAuditPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('令牌审核')),
      body: TokenAuditBody(store: store),
    );
  }
}

class TokenAuditBody extends StatefulWidget {
  const TokenAuditBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TokenAuditBody> createState() => _TokenAuditBodyState();
}

class _TokenAuditBodyState extends State<TokenAuditBody> {
  final _searchController = TextEditingController();
  late OperationsStore _store;
  late bool _ownsStore;
  String _statusFilter = '全部';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
  }

  @override
  void didUpdateWidget(covariant TokenAuditBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final allTokens = _store.apiTokens;
        final records = allTokens
            .where(
              (token) =>
                  (_statusFilter == '全部' ||
                      token.auditStatus == _statusFilter) &&
                  _matches(token, _query),
            )
            .toList(growable: false);
        final pending = allTokens
            .where(
              (token) =>
                  token.auditStatus == AccessCredentialAuditStatus.pending ||
                  token.auditStatus == AccessCredentialAuditStatus.supplement,
            )
            .length;
        final approved = allTokens
            .where(
              (token) =>
                  token.auditStatus == AccessCredentialAuditStatus.approved,
            )
            .length;
        final rejected = allTokens
            .where(
              (token) =>
                  token.auditStatus == AccessCredentialAuditStatus.rejected,
            )
            .length;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '令牌审核',
                description: '审核租户侧按应用提交的访问密钥申请，通过后令牌才可用于接口调用。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  ReviewMetricCard(
                    label: '待处理',
                    value: '$pending',
                    note: '含待审核与材料待补充',
                    highlight: pending > 0,
                  ),
                  ReviewMetricCard(
                    label: '审核通过',
                    value: '$approved',
                    note: '可用于服务端集成',
                  ),
                  ReviewMetricCard(
                    label: '审核未通过',
                    value: '$rejected',
                    note: '需租户重新提交',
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
                            title: '令牌申请列表',
                            description:
                                '筛选结果 ${records.length} 条 · 共 ${allTokens.length} 条',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            key: const ValueKey('token-audit-search'),
                            hintText: '搜索令牌、租户、应用或权限范围',
                            controller: _searchController,
                            onChanged: (value) =>
                                setState(() => _query = value.trim()),
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in _auditStatusFilters)
                                ChoiceChip(
                                  key: ValueKey('token-audit-filter-$status'),
                                  label: Text(status),
                                  selected: _statusFilter == status,
                                  onSelected: (_) =>
                                      setState(() => _statusFilter = status),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (records.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.rule_folder_outlined,
                        title: '暂无符合条件的令牌申请',
                        description: '调整审核状态或搜索关键词后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [20, 18, 18, 14, 14, 16],
                        labels: [
                          '令牌名称',
                          '所属租户 / 应用',
                          '权限范围',
                          '提交时间',
                          '审核状态',
                          '操作',
                        ],
                      ),
                      for (final (index, token) in records.indexed)
                        AccountTableRow(
                          key: ValueKey('token-audit-row-${token.id}'),
                          flex: const [20, 18, 18, 14, 14, 16],
                          showDivider: index != records.length - 1,
                          cells: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  token.localName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '平台令牌：${token.name}',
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
                                  token.tenantName.isEmpty
                                      ? token.ownerName
                                      : token.tenantName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            Text(
                              token.scope,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  token.createdAt,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  token.validityLabel,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            AccountStatusDot(
                              label: token.auditStatus,
                              color: _auditColor(token.auditStatus),
                              filled: true,
                            ),
                            RuQiRowActionsMenu(
                              semanticsLabel: '令牌审核操作',
                              actions: [
                                if (token.auditStatus !=
                                    AccessCredentialAuditStatus.approved) ...[
                                  RuQiRowAction('通过', () => _approve(token)),
                                  RuQiRowAction(
                                    '要求补充',
                                    () => _requestSupplement(token),
                                  ),
                                  RuQiRowAction('拒绝', () => _reject(token)),
                                ],
                                RuQiRowAction('查看', () => _showDetail(token)),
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
                      Icons.fact_check_outlined,
                      size: 19,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Text(
                        '客户通过 business-pc 创建密钥后会按「令牌规则」进入审核；'
                        '审核通过前令牌保持禁用，通过后自动启用并回写业务端。',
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

  bool _matches(AccessCredential token, String query) {
    final value = query.trim().toLowerCase();
    if (value.isEmpty) return true;
    return [
      token.id,
      token.name,
      token.localName,
      token.accessKeyId,
      token.maskedToken,
      token.scope,
      token.ownerName,
      token.tenantName,
      token.appName,
      token.auditStatus,
      token.reviewNote ?? '',
      token.validityLabel,
    ].any((item) => item.toLowerCase().contains(value));
  }

  Future<void> _approve(AccessCredential token) async {
    final confirmed = await showAccountConfirmDialog(
      context,
      title: '通过令牌审核',
      message: '通过后「${token.localName}」将自动启用，并允许 ${token.appName} 使用该令牌访问接口。',
      confirmLabel: '通过审核',
    );
    if (!confirmed || !mounted) return;
    _store.approveApiToken(token.id, note: '符合应用准入与权限范围要求');
    showAccountToast(context, '令牌审核已通过并启用');
  }

  Future<void> _requestSupplement(AccessCredential token) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => const _TokenReviewReasonDialog(
        title: '要求补充令牌材料',
        label: '补充要求',
        hintText: '说明需要补充的应用说明、用途或权限范围',
        confirmLabel: '发送补充要求',
      ),
    );
    if (note == null || !mounted) return;
    _store.requestApiTokenSupplement(token.id, note: note);
    showAccountToast(context, '已通知租户补充令牌材料');
  }

  Future<void> _reject(AccessCredential token) async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => const _TokenReviewReasonDialog(
        title: '拒绝令牌申请',
        label: '拒绝原因',
        hintText: '说明应用归属、用途或权限范围不符合要求的原因',
        confirmLabel: '确认拒绝',
        danger: true,
      ),
    );
    if (note == null || !mounted) return;
    _store.rejectApiToken(token.id, note: note);
    showAccountToast(context, '已拒绝令牌申请');
  }

  void _showDetail(AccessCredential token) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(token.localName),
        content: SizedBox(
          width: 540,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AccountInfoRow(
                  icon: Icons.apps_outlined,
                  title: token.appName,
                  description: '所属应用',
                ),
                AccountInfoRow(
                  icon: Icons.domain_outlined,
                  title: token.tenantName.isEmpty
                      ? token.ownerName
                      : token.tenantName,
                  description: '所属租户',
                ),
                AccountInfoRow(
                  icon: Icons.key_outlined,
                  title: token.maskedToken,
                  description: '权限范围：${token.scope}',
                ),
                AccountInfoRow(
                  icon: Icons.fact_check_outlined,
                  title: token.auditStatus,
                  description: token.reviewNote ?? '暂无审核备注',
                ),
                AccountInfoRow(
                  icon: Icons.event_available_outlined,
                  title: token.validityLabel,
                  description: '令牌有效期',
                ),
              ],
            ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Color _auditColor(String status) {
    return switch (status) {
      AccessCredentialAuditStatus.approved => accountGreen,
      AccessCredentialAuditStatus.rejected => accountRed,
      AccessCredentialAuditStatus.supplement => accountOrange,
      _ => Theme.of(context).colorScheme.primary,
    };
  }
}

class _TokenReviewReasonDialog extends StatefulWidget {
  const _TokenReviewReasonDialog({
    required this.title,
    required this.label,
    required this.hintText,
    required this.confirmLabel,
    this.danger = false,
  });

  final String title;
  final String label;
  final String hintText;
  final String confirmLabel;
  final bool danger;

  @override
  State<_TokenReviewReasonDialog> createState() =>
      _TokenReviewReasonDialogState();
}

class _TokenReviewReasonDialogState extends State<_TokenReviewReasonDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() => _errorText = '请填写${widget.label}');
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 500,
        child: TextField(
          key: const ValueKey('token-review-reason-field'),
          controller: _controller,
          autofocus: true,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hintText,
            errorText: _errorText,
          ),
          onChanged: (_) {
            if (_errorText != null) setState(() => _errorText = null);
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('token-review-reason-confirm'),
          onPressed: _submit,
          style: widget.danger
              ? FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                  foregroundColor: Theme.of(context).colorScheme.onError,
                )
              : null,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
