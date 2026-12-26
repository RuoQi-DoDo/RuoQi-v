// 卡包管理：管理当前租户的移动钱包、借记卡与信用卡。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../account_widgets.dart';

class CardWalletPage extends StatefulWidget {
  const CardWalletPage({
    super.key,
    required this.store,
    this.tenantName = defaultBusinessTenantName,
  });

  final CardWalletStore store;
  final String tenantName;

  @override
  State<CardWalletPage> createState() => _CardWalletPageState();
}

class _CardWalletPageState extends State<CardWalletPage> {
  CardWalletCategory? _filter;

  List<CardWalletAccount> get _accounts {
    final accounts = widget.store.accountsFor(widget.tenantName);
    final category = _filter;
    if (category == null) return accounts;
    return accounts
        .where((account) => account.category == category)
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) {
        final accounts = _accounts;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountPageHeader(
                title: '卡包管理',
                description: '管理支付宝、微信、MOMO 等移动钱包，以及银行卡、借记卡和信用卡。',
                actions: [
                  AccountPrimaryButton(
                    key: const ValueKey('card-wallet-add-open'),
                    label: '添加卡包',
                    icon: Icons.add_card_outlined,
                    onPressed: _addAccount,
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Wrap(
                spacing: RuQiSpacing.xs,
                runSpacing: RuQiSpacing.xs,
                children: [
                  ChoiceChip(
                    key: const ValueKey('card-wallet-filter-all'),
                    label: const Text('全部'),
                    selected: _filter == null,
                    onSelected: (_) => setState(() => _filter = null),
                  ),
                  for (final category in CardWalletCategory.values)
                    ChoiceChip(
                      key: ValueKey('card-wallet-filter-${category.name}'),
                      label: Text(category.label),
                      selected: _filter == category,
                      onSelected: (_) => setState(() => _filter = category),
                    ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: accounts.isEmpty
                    ? const AccountEmptyState(
                        icon: Icons.account_balance_wallet_outlined,
                        title: '暂无卡包',
                        description: '点击“添加卡包”绑定移动钱包、借记卡或信用卡。',
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final (index, account) in accounts.indexed) ...[
                            _CardWalletRow(
                              key: ValueKey('card-wallet-row-${account.id}'),
                              account: account,
                              onSetDefault: () =>
                                  widget.store.setDefault(account.id),
                              onToggleEnabled: () =>
                                  widget.store.toggleEnabled(account.id),
                              onRemove: () => _removeAccount(account),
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

  Future<void> _addAccount() async {
    final draft = await showDialog<CardWalletDraft>(
      context: context,
      builder: (_) => _AddCardWalletDialog(tenantName: widget.tenantName),
    );
    if (draft != null) {
      widget.store.add(draft);
    }
  }

  Future<void> _removeAccount(CardWalletAccount account) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('card-wallet-remove-dialog'),
        title: const Text('移除卡包'),
        content: Text('确认移除 ${account.provider} · ${account.accountNumber} 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: const ValueKey('card-wallet-remove-confirm'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('确认移除'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      widget.store.remove(account.id);
    }
  }
}

class _CardWalletRow extends StatelessWidget {
  const _CardWalletRow({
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
    final icon = switch (account.provider) {
      '微信' => Icons.chat_bubble_outline_rounded,
      '信用卡' || 'Visa' || 'Mastercard' || '银联信用卡' => Icons.credit_card_rounded,
      '支付宝' || 'MOMO' || '其他移动钱包' => Icons.account_balance_wallet_outlined,
      _ => Icons.account_balance_outlined,
    };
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
            child: Icon(icon, size: 21, color: muted),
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
                  '${account.provider} · ${account.accountNumber} · '
                  '${account.holderName}',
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
                  key: ValueKey('card-wallet-default-${account.id}'),
                  onPressed: onSetDefault,
                  child: const Text('设为默认'),
                ),
              TextButton(
                key: ValueKey('card-wallet-toggle-${account.id}'),
                onPressed: onToggleEnabled,
                child: Text(account.enabled ? '停用' : '启用'),
              ),
              TextButton(
                key: ValueKey('card-wallet-remove-${account.id}'),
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

class _AddCardWalletDialog extends StatefulWidget {
  const _AddCardWalletDialog({required this.tenantName});

  final String tenantName;

  @override
  State<_AddCardWalletDialog> createState() => _AddCardWalletDialogState();
}

class _AddCardWalletDialogState extends State<_AddCardWalletDialog> {
  final _nameController = TextEditingController(text: '支付宝');
  final _numberController = TextEditingController();
  final _holderController = TextEditingController();
  CardWalletCategory _category = CardWalletCategory.mobileWallet;
  String _provider = '支付宝';
  bool _isDefault = false;
  String? _nameError;
  String? _numberError;
  String? _holderError;

  @override
  void dispose() {
    _nameController.dispose();
    _numberController.dispose();
    _holderController.dispose();
    super.dispose();
  }

  List<String> get _providers => switch (_category) {
    CardWalletCategory.mobileWallet => ['支付宝', '微信', 'MOMO', '其他移动钱包'],
    CardWalletCategory.debitCard => ['银行卡', '招商银行', '工商银行', '建设银行'],
    CardWalletCategory.creditCard => ['信用卡', 'Visa', 'Mastercard', '银联信用卡'],
  };

  void _selectCategory(CardWalletCategory category) {
    final previousProvider = _provider;
    final nextProvider = switch (category) {
      CardWalletCategory.mobileWallet => '支付宝',
      CardWalletCategory.debitCard => '银行卡',
      CardWalletCategory.creditCard => '信用卡',
    };
    setState(() {
      _category = category;
      _provider = nextProvider;
      if (_nameController.text.trim().isEmpty ||
          _nameController.text.trim() == previousProvider) {
        _nameController.text = nextProvider;
      }
    });
  }

  void _submit() {
    final name = _nameController.text.trim();
    final number = _numberController.text.trim();
    final holder = _holderController.text.trim();
    setState(() {
      _nameError = name.isEmpty ? '请输入账户名称' : null;
      _numberError = number.isEmpty ? '请输入账号或卡号' : null;
      _holderError = holder.isEmpty ? '请输入持有人或户名' : null;
    });
    if (_nameError != null || _numberError != null || _holderError != null) {
      return;
    }
    Navigator.of(context).pop(
      CardWalletDraft(
        tenantName: widget.tenantName,
        category: _category,
        provider: _provider,
        name: name,
        accountNumber: number,
        holderName: holder,
        isDefault: _isDefault,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelLarge?.copyWith(
      fontWeight: FontWeight.w600,
    );
    return AlertDialog(
      key: const ValueKey('card-wallet-add-dialog'),
      title: const Text('添加卡包'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('账户类型', style: labelStyle),
              const SizedBox(height: RuQiSpacing.xs),
              Wrap(
                spacing: RuQiSpacing.xs,
                runSpacing: RuQiSpacing.xs,
                children: [
                  for (final category in CardWalletCategory.values)
                    ChoiceChip(
                      key: ValueKey(
                        'card-wallet-form-category-${category.name}',
                      ),
                      label: Text(category.label),
                      selected: _category == category,
                      onSelected: (_) => _selectCategory(category),
                    ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              Text('渠道 / 机构', style: labelStyle),
              const SizedBox(height: RuQiSpacing.xs),
              Wrap(
                spacing: RuQiSpacing.xs,
                runSpacing: RuQiSpacing.xs,
                children: [
                  for (final provider in _providers)
                    ChoiceChip(
                      key: ValueKey('card-wallet-form-provider-$provider'),
                      label: Text(provider),
                      selected: _provider == provider,
                      onSelected: (_) => setState(() => _provider = provider),
                    ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextField(
                key: const ValueKey('card-wallet-form-name'),
                controller: _nameController,
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
                decoration: InputDecoration(
                  labelText: '账户名称',
                  hintText: '例如：工资卡、支付宝常用账户',
                  errorText: _nameError,
                ),
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextField(
                key: const ValueKey('card-wallet-form-number'),
                controller: _numberController,
                onChanged: (_) {
                  if (_numberError != null) {
                    setState(() => _numberError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: '账号 / 卡号',
                  hintText: '请输入手机号、钱包账号或银行卡号',
                  errorText: _numberError,
                ),
              ),
              const SizedBox(height: RuQiSpacing.md),
              TextField(
                key: const ValueKey('card-wallet-form-holder'),
                controller: _holderController,
                onChanged: (_) {
                  if (_holderError != null) {
                    setState(() => _holderError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: '持有人 / 户名',
                  hintText: '请输入个人或企业名称',
                  errorText: _holderError,
                ),
              ),
              const SizedBox(height: RuQiSpacing.xs),
              SwitchListTile(
                key: const ValueKey('card-wallet-form-default'),
                contentPadding: EdgeInsets.zero,
                title: const Text('设为默认卡包'),
                subtitle: const Text('付款时优先使用此卡包'),
                value: _isDefault,
                onChanged: (value) => setState(() => _isDefault = value),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('card-wallet-form-submit'),
          onPressed: _submit,
          child: const Text('保存'),
        ),
      ],
    );
  }
}
