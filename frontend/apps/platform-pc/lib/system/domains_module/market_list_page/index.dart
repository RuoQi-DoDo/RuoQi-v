import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../settings_content_dialog.dart';
import 'market_rules_view.dart';

/// 应用域-应用市场：管理由应用域发布到租户应用市场的商品与规则。
class MarketListPage extends StatelessWidget {
  const MarketListPage({super.key, this.store});

  final TenantApplicationMarketStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('应用市场')),
      body: MarketListBody(store: store),
    );
  }
}

class MarketListBody extends StatefulWidget {
  const MarketListBody({super.key, this.store});

  final TenantApplicationMarketStore? store;

  @override
  State<MarketListBody> createState() => _MarketListBodyState();
}

class _MarketListBodyState extends State<MarketListBody> {
  String _query = '';
  String _status = '全部';
  bool _showRules = false;
  TenantApplicationAccessType? _accessType;

  TenantApplicationMarketStore get _store {
    return widget.store ?? TenantApplicationMarketStore.shared;
  }

  List<TenantApplicationAccessPolicy> _filtered(
    List<TenantApplicationAccessPolicy> items,
  ) {
    final query = _query.trim().toLowerCase();
    return [
      for (final item in items)
        if ((_status == '全部' ||
                (_status == '已上架' && item.published) ||
                (_status == '已下架' && !item.published)) &&
            (_accessType == null || item.accessType == _accessType) &&
            (query.isEmpty ||
                item.name.toLowerCase().contains(query) ||
                item.id.toLowerCase().contains(query) ||
                item.domainName.toLowerCase().contains(query) ||
                item.domainCode.toLowerCase().contains(query) ||
                item.description.toLowerCase().contains(query)))
          item,
    ];
  }

  void _togglePublished(TenantApplicationAccessPolicy item) {
    final published = !item.published;
    _store.setPublished(item.id, published);
    showAccountToast(context, '${item.name} 已${published ? '上架' : '下架'}');
  }

  Future<void> _editListing(TenantApplicationAccessPolicy item) async {
    TenantApplicationAccessPolicy? saved;
    await showSystemSettingsPanel<void>(
      context,
      title: '编辑市场商品',
      child: _MarketListingEditForm(
        item: item,
        onSave: (updated) {
          saved = updated;
          _store.updatePolicy(updated);
        },
      ),
    );
    if (saved != null && mounted) {
      showAccountToast(context, '${saved!.name} 已保存');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_showRules) {
      return MarketRulesView(
        store: _store,
        onBack: () => setState(() => _showRules = false),
      );
    }
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final allItems = _store.items;
        final items = _filtered(allItems);
        final published = allItems.where((item) => item.published).length;
        final review = allItems
            .where((item) => item.requiresPlatformReview)
            .length;
        final authorization = allItems
            .where((item) => item.usesUserAuthorization)
            .length;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '应用市场',
                description: '管理由应用域发布到租户应用市场的商品、来源、访问模式与上下架状态。',
                actions: [
                  AccountOutlineButton(
                    key: const ValueKey('market-open-rules'),
                    label: '市场规则',
                    icon: Icons.rule_rounded,
                    onPressed: () => setState(() => _showRules = true),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  AccountMetric(label: '商品总数', value: '${allItems.length}'),
                  AccountMetric(label: '已上架', value: '$published'),
                  AccountMetric(label: '平台审核', value: '$review'),
                  AccountMetric(label: '用户授权', value: '$authorization'),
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
                            title: '市场商品列表',
                            description:
                                '筛选结果 ${items.length} 条 · 共 '
                                '${allItems.length} 条。商品来源必须是应用域，门户不参与发布。',
                          ),
                          const SizedBox(height: RuQiSpacing.md),
                          RuQiSearchField(
                            hintText: '搜索商品名称、来源应用域、编码或说明',
                            onChanged: (value) {
                              setState(() => _query = value.trim());
                            },
                          ),
                          const SizedBox(height: RuQiSpacing.sm),
                          Wrap(
                            spacing: RuQiSpacing.xs,
                            runSpacing: RuQiSpacing.xs,
                            children: [
                              for (final status in const ['全部', '已上架', '已下架'])
                                ChoiceChip(
                                  label: Text(status),
                                  selected: _status == status,
                                  onSelected: (_) {
                                    setState(() => _status = status);
                                  },
                                ),
                              ChoiceChip(
                                label: const Text('全部访问模式'),
                                selected: _accessType == null,
                                onSelected: (_) {
                                  setState(() => _accessType = null);
                                },
                              ),
                              for (final accessType
                                  in TenantApplicationAccessType.values)
                                ChoiceChip(
                                  label: Text(
                                    accessType ==
                                            TenantApplicationAccessType
                                                .platformReview
                                        ? '平台审核'
                                        : '用户授权',
                                  ),
                                  selected: _accessType == accessType,
                                  onSelected: (_) {
                                    setState(() => _accessType = accessType);
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    if (items.isEmpty)
                      const AccountEmptyState(
                        icon: Icons.storefront_outlined,
                        title: '暂无符合条件的市场商品',
                        description: '调整搜索关键词、上下架状态或访问模式后重试。',
                      )
                    else ...[
                      const AccountTableHeader(
                        flex: [24, 18, 14, 14, 10, 10],
                        labels: ['市场商品', '来源应用域', '发布编码', '访问模式', '状态', '操作'],
                      ),
                      for (final (index, item) in items.indexed)
                        AccountTableRow(
                          key: ValueKey('market-listing-row-${item.id}'),
                          flex: const [24, 18, 14, 14, 10, 10],
                          showDivider: index != items.length - 1,
                          cells: [
                            Row(
                              children: [
                                AccountAvatar(label: item.name, size: 30),
                                const SizedBox(width: RuQiSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        item.description,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall
                                            ?.copyWith(
                                              color: accountMuted(context),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  item.domainName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Text(
                                  item.domainCode,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: accountMuted(context)),
                                ),
                              ],
                            ),
                            Text(
                              item.id,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RuQiTextStyles.mono,
                            ),
                            AccountStatusDot(
                              label: item.accessTypeLabel,
                              color: item.usesUserAuthorization
                                  ? accountGreen
                                  : context.accountPrimary,
                            ),
                            AccountStatusDot(
                              label: item.published ? '已上架' : '已下架',
                              color: item.published
                                  ? accountGreen
                                  : accountMuted(context),
                              filled: true,
                            ),
                            RuQiRowActionsMenu(
                              key: ValueKey('market-actions-${item.id}'),
                              actions: [
                                RuQiRowAction('编辑', () => _editListing(item)),
                                RuQiRowAction(
                                  item.published ? '下架' : '上架',
                                  () => _togglePublished(item),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MarketListingEditForm extends StatefulWidget {
  const _MarketListingEditForm({required this.item, required this.onSave});

  final TenantApplicationAccessPolicy item;
  final ValueChanged<TenantApplicationAccessPolicy> onSave;

  @override
  State<_MarketListingEditForm> createState() => _MarketListingEditFormState();
}

class _MarketListingEditFormState extends State<_MarketListingEditForm> {
  late final TextEditingController _name;
  late final TextEditingController _description;
  late TenantApplicationAccessType _accessType;
  late bool _published;
  String? _error;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.item.name);
    _description = TextEditingController(text: widget.item.description);
    _accessType = widget.item.accessType;
    _published = widget.item.published;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = '市场名称不能为空');
      return;
    }
    widget.onSave(
      widget.item.copyWith(
        name: name,
        description: _description.text.trim(),
        accessType: _accessType,
        published: _published,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(RuQiSpacing.md),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  child: Text(
                    '市场商品只能关联应用域，不能关联门户。当前来源：'
                    '${widget.item.domainName} / ${widget.item.domainCode}。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.6,
                    ),
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                RuQiTextField(
                  controller: _name,
                  label: '市场名称',
                  isRequired: true,
                ),
                const SizedBox(height: RuQiSpacing.md),
                _ReadonlyField(label: '发布编码', value: widget.item.id),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<TenantApplicationAccessType>(
                  value: _accessType,
                  label: '访问模式',
                  options: const [
                    RuQiSelectOption(
                      value: TenantApplicationAccessType.platformReview,
                      label: '平台审核 · 提交资料并等待平台准入',
                    ),
                    RuQiSelectOption(
                      value: TenantApplicationAccessType.userAuthorization,
                      label: '用户授权 · 确认授权范围后立即生效',
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _accessType = value);
                    }
                  },
                ),
                if (_accessType ==
                    TenantApplicationAccessType.userAuthorization) ...[
                  const SizedBox(height: RuQiSpacing.sm),
                  Text(
                    widget.item.authorizationScopes.isEmpty
                        ? '尚未配置授权范围。'
                        : '授权范围：${widget.item.authorizationScopes.join('、')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  controller: _description,
                  label: '市场说明',
                  maxLines: 4,
                ),
                const SizedBox(height: RuQiSpacing.md),
                SwitchListTile(
                  value: _published,
                  onChanged: (value) => setState(() => _published = value),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('上架到应用市场'),
                  subtitle: const Text('下架后已订阅用户保留历史数据，但不再允许新订阅。'),
                ),
                if (_error != null) ...[
                  const SizedBox(height: RuQiSpacing.sm),
                  Text(
                    _error!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RuQiSpacing.lg,
            RuQiSpacing.sm,
            RuQiSpacing.lg,
            RuQiSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.tertiary(context),
                child: const Text('取消'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              FilledButton(
                onPressed: _save,
                style: RuQiButtonStyles.primary(context),
                child: const Text('保存修改'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  const _ReadonlyField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label, enabled: false),
      child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
