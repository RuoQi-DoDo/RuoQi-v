import 'package:material_ui/material_ui.dart';

import 'tenant_context.dart';

enum CardWalletCategory {
  mobileWallet('移动钱包'),
  debitCard('借记卡'),
  creditCard('信用卡');

  const CardWalletCategory(this.label);

  final String label;
}

class CardWalletAccount {
  const CardWalletAccount({
    required this.id,
    this.tenantName = defaultBusinessTenantName,
    required this.category,
    required this.provider,
    required this.name,
    required this.accountNumber,
    required this.holderName,
    this.enabled = true,
    this.isDefault = false,
  });

  final String id;
  final String tenantName;
  final CardWalletCategory category;
  final String provider;
  final String name;
  final String accountNumber;
  final String holderName;
  final bool enabled;
  final bool isDefault;

  CardWalletAccount copyWith({bool? enabled, bool? isDefault}) {
    return CardWalletAccount(
      id: id,
      tenantName: tenantName,
      category: category,
      provider: provider,
      name: name,
      accountNumber: accountNumber,
      holderName: holderName,
      enabled: enabled ?? this.enabled,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class CardWalletDraft {
  const CardWalletDraft({
    required this.category,
    required this.provider,
    required this.name,
    required this.accountNumber,
    required this.holderName,
    this.tenantName = defaultBusinessTenantName,
    this.isDefault = false,
  });

  final String tenantName;
  final CardWalletCategory category;
  final String provider;
  final String name;
  final String accountNumber;
  final String holderName;
  final bool isDefault;
}

class CardWalletStore extends ChangeNotifier {
  CardWalletStore({List<CardWalletAccount>? accounts})
    : accounts = List.of(accounts ?? initialCardWalletAccounts);

  static final CardWalletStore shared = CardWalletStore();

  final List<CardWalletAccount> accounts;
  int _sequence = 100;

  List<CardWalletAccount> accountsFor(String tenantName) {
    return accounts
        .where((account) => account.tenantName == tenantName)
        .toList(growable: false);
  }

  CardWalletAccount add(CardWalletDraft draft) {
    final tenantAccounts = accountsFor(draft.tenantName);
    final shouldDefault = draft.isDefault || tenantAccounts.isEmpty;
    if (shouldDefault) {
      for (var index = 0; index < accounts.length; index++) {
        if (accounts[index].tenantName == draft.tenantName) {
          accounts[index] = accounts[index].copyWith(isDefault: false);
        }
      }
    }
    _sequence++;
    final account = CardWalletAccount(
      id: 'CW${_sequence.toString().padLeft(4, '0')}',
      tenantName: draft.tenantName,
      category: draft.category,
      provider: draft.provider.trim(),
      name: draft.name.trim(),
      accountNumber: maskCardWalletNumber(draft.accountNumber, draft.category),
      holderName: draft.holderName.trim(),
      isDefault: shouldDefault,
    );
    accounts.insert(0, account);
    notifyListeners();
    return account;
  }

  void setDefault(String id) {
    final index = accounts.indexWhere((account) => account.id == id);
    if (index < 0) return;
    final tenantName = accounts[index].tenantName;
    for (var current = 0; current < accounts.length; current++) {
      if (accounts[current].tenantName != tenantName) continue;
      accounts[current] = accounts[current].copyWith(
        isDefault: current == index,
        enabled: current == index ? true : accounts[current].enabled,
      );
    }
    notifyListeners();
  }

  void toggleEnabled(String id) {
    final index = accounts.indexWhere((account) => account.id == id);
    if (index < 0) return;
    final account = accounts[index];
    final nextEnabled = !account.enabled;
    accounts[index] = account.copyWith(
      enabled: nextEnabled,
      isDefault: nextEnabled ? account.isDefault : false,
    );
    notifyListeners();
  }

  void remove(String id) {
    final index = accounts.indexWhere((account) => account.id == id);
    if (index < 0) return;
    final removed = accounts.removeAt(index);
    if (removed.isDefault) {
      final replacement = accounts.indexWhere(
        (account) =>
            account.tenantName == removed.tenantName && account.enabled,
      );
      if (replacement >= 0) {
        accounts[replacement] = accounts[replacement].copyWith(isDefault: true);
      }
    }
    notifyListeners();
  }
}

String maskCardWalletNumber(String raw, CardWalletCategory category) {
  final value = raw.trim();
  if (value.contains('@')) {
    final parts = value.split('@');
    final prefix = parts.first.length <= 2
        ? parts.first
        : parts.first.substring(0, 2);
    return '$prefix***@${parts.last}';
  }
  final compact = value.replaceAll(RegExp(r'[\s-]'), '');
  if (compact.length <= 4) return compact;
  if (category == CardWalletCategory.mobileWallet && compact.length >= 7) {
    return '${compact.substring(0, 3)}***${compact.substring(compact.length - 4)}';
  }
  return '**** ${compact.substring(compact.length - 4)}';
}

const initialCardWalletAccounts = <CardWalletAccount>[
  CardWalletAccount(
    id: 'CW0001',
    category: CardWalletCategory.mobileWallet,
    provider: '支付宝',
    name: '支付宝常用账户',
    accountNumber: 'ali***@ruoqi.example',
    holderName: '星云科技有限公司',
    isDefault: true,
  ),
  CardWalletAccount(
    id: 'CW0002',
    category: CardWalletCategory.mobileWallet,
    provider: '微信',
    name: '微信支付',
    accountNumber: 'wx***8828',
    holderName: '星云科技有限公司',
  ),
  CardWalletAccount(
    id: 'CW0003',
    category: CardWalletCategory.mobileWallet,
    provider: 'MOMO',
    name: 'MOMO 钱包',
    accountNumber: 'momo***6688',
    holderName: '星云科技有限公司',
  ),
  CardWalletAccount(
    id: 'CW0004',
    category: CardWalletCategory.debitCard,
    provider: '招商银行',
    name: '企业结算借记卡',
    accountNumber: '**** 8821',
    holderName: '星云科技有限公司',
  ),
  CardWalletAccount(
    id: 'CW0005',
    category: CardWalletCategory.creditCard,
    provider: '信用卡',
    name: '建设银行信用卡',
    accountNumber: '**** 5632',
    holderName: '星云科技有限公司',
  ),
  CardWalletAccount(
    id: 'CW0006',
    tenantName: '蓝海贸易有限公司',
    category: CardWalletCategory.mobileWallet,
    provider: '支付宝',
    name: '蓝海企业支付宝',
    accountNumber: 'blue***@ruoqi.example',
    holderName: '蓝海贸易有限公司',
    isDefault: true,
  ),
  CardWalletAccount(
    id: 'CW0007',
    tenantName: '蓝海贸易有限公司',
    category: CardWalletCategory.debitCard,
    provider: '招商银行',
    name: '蓝海结算借记卡',
    accountNumber: '**** 2048',
    holderName: '蓝海贸易有限公司',
  ),
  CardWalletAccount(
    id: 'CW0008',
    tenantName: '恒信金融服务有限公司',
    category: CardWalletCategory.mobileWallet,
    provider: '微信',
    name: '恒信微信支付',
    accountNumber: 'wx***9901',
    holderName: '恒信金融服务有限公司',
    isDefault: true,
  ),
  CardWalletAccount(
    id: 'CW0009',
    tenantName: '恒信金融服务有限公司',
    category: CardWalletCategory.creditCard,
    provider: '银联信用卡',
    name: '恒信商务信用卡',
    accountNumber: '**** 7812',
    holderName: '恒信金融服务有限公司',
  ),
];
