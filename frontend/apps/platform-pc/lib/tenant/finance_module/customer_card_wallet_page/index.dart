import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

const _allTenants = '__all_customers__';

/// 客户卡包（运营后台）——跨租户查看并管理客户的移动钱包与银行卡。
class CustomerCardWalletPage extends StatelessWidget {
  const CustomerCardWalletPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户卡包')),
      body: CustomerCardWalletBody(store: store),
    );
  }
}

class CustomerCardWalletBody extends StatefulWidget {
  const CustomerCardWalletBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<CustomerCardWalletBody> createState() => _CustomerCardWalletBodyState();
}

class _CustomerCardWalletBodyState extends State<CustomerCardWalletBody> {
  final _searchController = TextEditingController();
  String _query = '';
  String _tenant = _allTenants;
  CardWalletCategory? _category;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CardWalletAccount> get _accounts {
    final keyword = _query.trim().toLowerCase();
    return widget.store.cardWalletStore.accounts
        .where((account) {
          if (_tenant != _allTenants && account.tenantName != _tenant) {
            return false;
          }
          if (_category != null && account.category != _category) return false;
          if (keyword.isEmpty) return true;
          return [
            account.tenantName,
            account.provider,
            account.name,
            account.accountNumber,
            account.holderName,
            account.category.label,
          ].any((value) => value.toLowerCase().contains(keyword));
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store.cardWalletStore,
      builder: (context, _) {
        final accounts = _accounts;
        final tenantNames = widget.store.billingStore.tenantNames;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '客户卡包',
                description: '跨租户查看并管理客户的支付宝、微信、MOMO 等移动钱包及借记卡、信用卡。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SizedBox(
                    width: 300,
                    child: RuQiSearchField(
                      key: const ValueKey('customer-card-wallet-search'),
                      hintText: '搜索客户、机构、账户名称或卡号',
                      controller: _searchController,
                      onChanged: (value) =>
                          setState(() => _query = value.trim()),
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: RuQiSelectField<String>(
                      key: const ValueKey('customer-card-wallet-tenant'),
                      value: _tenant,
                      label: '所属客户',
                      options: [
                        const RuQiSelectOption(
                          value: _allTenants,
                          label: '全部客户',
                        ),
                        for (final tenant in tenantNames)
                          RuQiSelectOption(value: tenant, label: tenant),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _tenant = value);
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              Wrap(
                spacing: RuQiSpacing.xs,
                runSpacing: RuQiSpacing.xs,
                children: [
                  ChoiceChip(
                    key: const ValueKey('customer-card-wallet-category-all'),
                    label: const Text('全部'),
                    selected: _category == null,
                    onSelected: (_) => setState(() => _category = null),
                  ),
                  for (final category in CardWalletCategory.values)
                    ChoiceChip(
                      key: ValueKey(
                        'customer-card-wallet-category-${category.name}',
                      ),
                      label: Text(category.label),
                      selected: _category == category,
                      onSelected: (_) => setState(() => _category = category),
                    ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: accounts.isEmpty
                    ? const AccountEmptyState(
                        icon: Icons.account_balance_wallet_outlined,
                        title: '暂无符合条件的客户卡包',
                        description: '调整客户、类型或搜索关键词后重试。',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (index, account) in accounts.indexed) ...[
                            _CustomerCardWalletRow(
                              key: ValueKey(
                                'customer-card-wallet-row-${account.id}',
                              ),
                              account: account,
                              onSetDefault: () => widget.store.cardWalletStore
                                  .setDefault(account.id),
                              onToggleEnabled: () => widget
                                  .store
                                  .cardWalletStore
                                  .toggleEnabled(account.id),
                              onRemove: () => _remove(account),
                            ),
                            if (index != accounts.length - 1)
                              const Divider(height: 1),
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

  Future<void> _remove(CardWalletAccount account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('customer-card-wallet-remove-dialog'),
        title: const Text('移除客户卡包'),
        content: Text(
          '确认移除 ${account.tenantName} 的 ${account.provider} · '
          '${account.accountNumber} 吗？',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: const ValueKey('customer-card-wallet-remove-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确认移除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.store.cardWalletStore.remove(account.id);
    }
  }
}

class _CustomerCardWalletRow extends StatelessWidget {
  const _CustomerCardWalletRow({
    super.key,
    required this.account,
    required this.onSetDefault,
    required this.onToggleEnabled,
    required this.onRemove,
  });

  final CardWalletAccount account;
  final VoidCallback onSetDefault;
  final VoidCallback onToggleEnabled;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.lg,
        vertical: RuQiSpacing.md,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: muted.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(Icons.account_balance_wallet_outlined, color: muted),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: RuQiSpacing.sm,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      account.name,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    AccountStatusDot(
                      label: account.category.label,
                      color: muted,
                      filled: true,
                    ),
                    if (account.isDefault)
                      const AccountStatusDot(
                        label: '默认',
                        color: accountGreen,
                        filled: true,
                      ),
                    AccountStatusDot(
                      label: account.enabled ? '已启用' : '已停用',
                      color: account.enabled
                          ? accountGreen
                          : theme.colorScheme.error,
                      filled: true,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${account.tenantName} · ${account.provider} · '
                  '${account.accountNumber} · ${account.holderName}',
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Wrap(
            spacing: RuQiSpacing.xs,
            runSpacing: RuQiSpacing.xs,
            children: [
              if (!account.isDefault)
                TextButton(
                  key: ValueKey('customer-card-wallet-default-${account.id}'),
                  onPressed: onSetDefault,
                  child: const Text('设为默认'),
                ),
              TextButton(
                key: ValueKey('customer-card-wallet-toggle-${account.id}'),
                onPressed: onToggleEnabled,
                child: Text(account.enabled ? '停用' : '启用'),
              ),
              TextButton(
                key: ValueKey('customer-card-wallet-remove-${account.id}'),
                onPressed: onRemove,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: const Text('移除'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
