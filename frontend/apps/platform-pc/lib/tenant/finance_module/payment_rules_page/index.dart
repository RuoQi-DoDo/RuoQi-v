import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

const _collectionMethods = ['微信', '支付宝', '对公转账'];
const _payoutMethods = ['银行转账', '微信', '支付宝'];
const _payoutCycles = ['T+1', 'T+7', '周结', '月结'];
const _payoutAmounts = [10, 50, 100, 500, 1000, 5000];
const _refundDays = [1, 3, 5, 7, 10, 15];

enum _PaymentStrategy { collection, payout }

/// 收款策略（运营后台）——租户充值收款方式与单笔限额。
class CollectionRulesPage extends StatelessWidget {
  const CollectionRulesPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('收款策略')),
      body: CollectionRulesBody(store: store),
    );
  }
}

/// 付款策略（运营后台）——平台付款方式、退款规则、结算周期与最低付款金额。
class PayoutRulesPage extends StatelessWidget {
  const PayoutRulesPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('付款策略')),
      body: PayoutRulesBody(store: store),
    );
  }
}

class CollectionRulesBody extends StatelessWidget {
  const CollectionRulesBody({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return _PaymentStrategyBody(
      store: store,
      strategy: _PaymentStrategy.collection,
    );
  }
}

class PayoutRulesBody extends StatelessWidget {
  const PayoutRulesBody({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return _PaymentStrategyBody(
      store: store,
      strategy: _PaymentStrategy.payout,
    );
  }
}

class _PaymentStrategyBody extends StatefulWidget {
  const _PaymentStrategyBody({required this.store, required this.strategy});

  final OperationsStore store;
  final _PaymentStrategy strategy;

  @override
  State<_PaymentStrategyBody> createState() => _PaymentStrategyBodyState();
}

class _PaymentStrategyBodyState extends State<_PaymentStrategyBody> {
  late PaymentRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.store.billingStore.paymentRules;
  }

  String get _title => switch (widget.strategy) {
    _PaymentStrategy.collection => '收款策略',
    _PaymentStrategy.payout => '付款策略',
  };

  String get _description => switch (widget.strategy) {
    _PaymentStrategy.collection => '统一配置全局收款限额，并按微信、支付宝、对公转账分别设置启用状态与独立限额。',
    _PaymentStrategy.payout => '统一配置平台向租户付款及租户申请退款的渠道、流程、周期与限额。',
  };

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(title: _title, description: _description),
          const SizedBox(height: RuQiSpacing.lg),
          switch (widget.strategy) {
            _PaymentStrategy.collection => _buildCollection(context),
            _PaymentStrategy.payout => _buildPayout(context),
          },
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleActions(
            resetKey: const ValueKey('payment-rules-reset'),
            saveKey: const ValueKey('payment-rules-save'),
            onReset: () => setState(() {
              _config = widget.store.billingStore.paymentRules;
            }),
            onSave: _save,
          ),
        ],
      ),
    );
  }

  Widget _buildCollection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '全局策略',
                description: '作为全部收款类型的默认单笔限额；单独配置的收款类型会覆盖对应设置。',
              ),
              const SizedBox(height: RuQiSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: RuQiSpacing.md),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  SizedBox(
                    width: 240,
                    child: RuQiSelectField<int>(
                      key: const ValueKey('payment-rule-min'),
                      value: _config.minRechargeAmount,
                      label: '全局单笔最低收款',
                      options: [
                        for (final amount in _collectionMinOptions(
                          _config.minRechargeAmount,
                        ))
                          RuQiSelectOption(value: amount, label: '¥ $amount'),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _config = _config.copyWith(
                              minRechargeAmount: value,
                            );
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: RuQiSelectField<int>(
                      key: const ValueKey('payment-rule-max'),
                      value: _config.maxRechargeAmount,
                      label: '全局单笔最高收款',
                      options: [
                        for (final amount in _collectionMaxOptions(
                          _config.maxRechargeAmount,
                        ))
                          RuQiSelectOption(value: amount, label: '¥ $amount'),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _config = _config.copyWith(
                              maxRechargeAmount: value,
                            );
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: RuQiSpacing.xs),
          child: AccountSectionTitle(
            title: '收款类型策略',
            description: '按收款类型启用，并选择沿用全局策略或单独配置单笔限额。',
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        for (final (index, method) in _collectionMethods.indexed) ...[
          _buildCollectionMethodPanel(method),
          if (index != _collectionMethods.length - 1)
            const SizedBox(height: RuQiSpacing.md),
        ],
      ],
    );
  }

  Widget _buildCollectionMethodPanel(String method) {
    final enabled = _config.enabledMethods.contains(method);
    final rule = _config.collectionMethodRules[method];
    final custom = rule != null && !rule.useGlobalStrategy;
    final effective = _config.effectiveCollectionRuleFor(method);
    final icon = switch (method) {
      '微信' => Icons.chat_bubble_outline_rounded,
      '支付宝' => Icons.account_balance_wallet_outlined,
      _ => Icons.account_balance_outlined,
    };
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: RuQiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      custom ? '使用单独策略' : '沿用全局单笔最低收款与最高收款设置',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                key: ValueKey('payment-rule-method-$method'),
                value: enabled,
                onChanged: (selected) {
                  final next = Set<String>.of(_config.enabledMethods);
                  if (selected) {
                    next.add(method);
                  } else {
                    next.remove(method);
                  }
                  setState(() {
                    _config = _config.copyWith(enabledMethods: next);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          OperationsRuleSwitch(
            key: ValueKey('payment-rule-collection-custom-$method'),
            title: '单独配置策略',
            subtitle: custom
                ? '仅对 $method 生效，不再继承全局默认限额。'
                : '关闭时继承全局限额；开启后可覆盖当前收款类型。',
            value: custom,
            onChanged: (value) {
              final nextRule = value
                  ? _newCustomCollectionRule()
                  : (rule ?? _newCustomCollectionRule()).copyWith(
                      useGlobalStrategy: true,
                    );
              _updateCollectionRule(method, nextRule);
            },
          ),
          const SizedBox(height: RuQiSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: RuQiSpacing.md,
              vertical: RuQiSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '当前生效：单笔 ¥ ${effective.minRechargeAmount} - '
              '¥ ${effective.maxRechargeAmount}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (custom) ...[
            const SizedBox(height: RuQiSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: RuQiSpacing.md),
            Wrap(
              spacing: RuQiSpacing.md,
              runSpacing: RuQiSpacing.md,
              children: [
                SizedBox(
                  width: 220,
                  child: RuQiSelectField<int>(
                    key: ValueKey('payment-rule-collection-$method-min'),
                    value: effective.minRechargeAmount,
                    label: '单笔最低收款',
                    options: [
                      for (final amount in _collectionMinOptions(
                        effective.minRechargeAmount,
                      ))
                        RuQiSelectOption(value: amount, label: '¥ $amount'),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _updateCollectionRule(
                          method,
                          effective.copyWith(minRechargeAmount: value),
                        );
                      }
                    },
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: RuQiSelectField<int>(
                    key: ValueKey('payment-rule-collection-$method-max'),
                    value: effective.maxRechargeAmount,
                    label: '单笔最高收款',
                    options: [
                      for (final amount in _collectionMaxOptions(
                        effective.maxRechargeAmount,
                      ))
                        RuQiSelectOption(value: amount, label: '¥ $amount'),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _updateCollectionRule(
                          method,
                          effective.copyWith(maxRechargeAmount: value),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  List<int> _collectionMinOptions(int current) {
    return <int>{
      ...const [1, 10, 50, 100, 500],
      current,
    }.toList()..sort();
  }

  List<int> _collectionMaxOptions(int current) {
    return <int>{
      ...const [1000, 5000, 10000, 50000, 100000],
      current,
    }.toList()..sort();
  }

  CollectionMethodRuleConfig _newCustomCollectionRule() {
    return CollectionMethodRuleConfig(
      useGlobalStrategy: false,
      minRechargeAmount: _config.minRechargeAmount,
      maxRechargeAmount: _config.maxRechargeAmount,
    );
  }

  void _updateCollectionRule(String method, CollectionMethodRuleConfig rule) {
    final next = Map<String, CollectionMethodRuleConfig>.of(
      _config.collectionMethodRules,
    );
    next[method] = rule;
    setState(() {
      _config = _config.copyWith(collectionMethodRules: next);
    });
  }

  Widget _buildRefundPanel() {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '退款',
            description: '租户充值资金原路退回时使用的独立付款类型策略。',
          ),
          const SizedBox(height: RuQiSpacing.sm),
          const Divider(height: 1),
          OperationsRuleSwitch(
            key: const ValueKey('payment-rule-refund'),
            title: '允许租户申请充值退款',
            subtitle: '关闭后，租户申请退款页将无法提交申请，已发起的退款也不会生效。',
            value: _config.allowRefund,
            onChanged: (value) {
              setState(() {
                _config = _config.copyWith(allowRefund: value);
              });
            },
          ),
          OperationsRuleSwitch(
            key: const ValueKey('payment-rule-refund-review'),
            title: '退款申请须经平台审核',
            subtitle: '开启后申请进入付款审核队列；关闭后提交即进入退款处理流程。',
            value: _config.requireRefundReview,
            onChanged: (value) {
              setState(() {
                _config = _config.copyWith(requireRefundReview: value);
              });
            },
          ),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: RuQiSpacing.md),
          SizedBox(
            width: 260,
            child: RuQiSelectField<int>(
              key: const ValueKey('payment-rule-refund-days'),
              value: _config.refundProcessingDays,
              label: '退款处理周期',
              helperText: '展示在租户退款申请提示中',
              options: [
                for (final days in _refundDays)
                  RuQiSelectOption(value: days, label: '$days 个工作日'),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _config = _config.copyWith(refundProcessingDays: value);
                  });
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayout(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '全局策略',
                description: '作为全部付款类型的默认规则；单独配置的付款类型会覆盖对应设置。',
              ),
              const SizedBox(height: RuQiSpacing.md),
              const Divider(height: 1),
              const SizedBox(height: RuQiSpacing.md),
              Wrap(
                spacing: RuQiSpacing.md,
                runSpacing: RuQiSpacing.md,
                children: [
                  SizedBox(
                    width: 240,
                    child: RuQiSelectField<String>(
                      key: const ValueKey('payment-rule-payout-cycle'),
                      value: _config.payoutCycle,
                      label: '全局结算周期',
                      options: [
                        for (final cycle in _payoutCycles)
                          RuQiSelectOption(value: cycle, label: cycle),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _config = _config.copyWith(payoutCycle: value);
                          });
                        }
                      },
                    ),
                  ),
                  SizedBox(
                    width: 240,
                    child: RuQiSelectField<int>(
                      key: const ValueKey('payment-rule-payout-min'),
                      value: _config.minPayoutAmount,
                      label: '全局最低付款',
                      options: [
                        for (final amount in _payoutAmounts)
                          RuQiSelectOption(value: amount, label: '¥ $amount'),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _config = _config.copyWith(minPayoutAmount: value);
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: RuQiSpacing.md),
              const Divider(height: 1),
              OperationsRuleSwitch(
                key: const ValueKey('payment-rule-auto-payout'),
                title: '全局自动付款',
                subtitle: '开启后达到结算条件自动发起付款；关闭后由运营人工确认。',
                value: _config.autoPayout,
                onChanged: (value) {
                  setState(() {
                    _config = _config.copyWith(autoPayout: value);
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: RuQiSpacing.xs),
          child: AccountSectionTitle(
            title: '付款类型策略',
            description: '按付款类型启用，并选择沿用全局策略或单独配置。',
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        for (final (index, method) in _payoutMethods.indexed) ...[
          _buildPayoutMethodPanel(method),
          if (index != _payoutMethods.length - 1)
            const SizedBox(height: RuQiSpacing.md),
        ],
        const SizedBox(height: RuQiSpacing.md),
        _buildRefundPanel(),
      ],
    );
  }

  Widget _buildPayoutMethodPanel(String method) {
    final enabled = _config.payoutMethods.contains(method);
    final rule = _config.payoutMethodRules[method];
    final custom = rule != null && !rule.useGlobalStrategy;
    final effective = _config.effectivePayoutRuleFor(method);
    final icon = switch (method) {
      '银行转账' => Icons.account_balance_outlined,
      '微信' => Icons.chat_bubble_outline_rounded,
      _ => Icons.account_balance_wallet_outlined,
    };
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: RuQiSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      custom ? '使用单独策略' : '沿用全局结算周期、最低付款金额与自动付款设置',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch(
                key: ValueKey('payment-rule-payout-method-$method'),
                value: enabled,
                onChanged: (selected) {
                  final next = Set<String>.of(_config.payoutMethods);
                  if (selected) {
                    next.add(method);
                  } else {
                    next.remove(method);
                  }
                  setState(() {
                    _config = _config.copyWith(payoutMethods: next);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          OperationsRuleSwitch(
            key: ValueKey('payment-rule-payout-custom-$method'),
            title: '单独配置策略',
            subtitle: custom
                ? '仅对 $method 生效，不再继承全局默认值。'
                : '关闭时继承全局策略；开启后可覆盖当前付款类型。',
            value: custom,
            onChanged: (value) {
              final nextRule = value
                  ? _newCustomRule()
                  : (rule ?? _newCustomRule()).copyWith(
                      useGlobalStrategy: true,
                    );
              _updatePayoutRule(method, nextRule);
            },
          ),
          const SizedBox(height: RuQiSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: RuQiSpacing.md,
              vertical: RuQiSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest
                  .withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '当前生效：${effective.payoutCycle} · '
              '最低 ¥ ${effective.minPayoutAmount} · '
              '${effective.autoPayout ? '自动付款' : '人工确认'}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (custom) ...[
            const SizedBox(height: RuQiSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: RuQiSpacing.md),
            Wrap(
              spacing: RuQiSpacing.md,
              runSpacing: RuQiSpacing.md,
              children: [
                SizedBox(
                  width: 220,
                  child: RuQiSelectField<String>(
                    key: ValueKey('payment-rule-payout-$method-cycle'),
                    value: effective.payoutCycle,
                    label: '结算周期',
                    options: [
                      for (final cycle in _payoutCycles)
                        RuQiSelectOption(value: cycle, label: cycle),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _updatePayoutRule(
                          method,
                          effective.copyWith(payoutCycle: value),
                        );
                      }
                    },
                  ),
                ),
                SizedBox(
                  width: 220,
                  child: RuQiSelectField<int>(
                    key: ValueKey('payment-rule-payout-$method-min'),
                    value: effective.minPayoutAmount,
                    label: '单笔最低付款',
                    options: [
                      for (final amount in _payoutAmounts)
                        RuQiSelectOption(value: amount, label: '¥ $amount'),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _updatePayoutRule(
                          method,
                          effective.copyWith(minPayoutAmount: value),
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.md),
            const Divider(height: 1),
            OperationsRuleSwitch(
              key: ValueKey('payment-rule-payout-$method-auto'),
              title: '自动付款',
              subtitle: '仅控制 $method 类型是否自动发起付款。',
              value: effective.autoPayout,
              onChanged: (value) {
                _updatePayoutRule(
                  method,
                  effective.copyWith(autoPayout: value),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  PayoutMethodRuleConfig _newCustomRule() {
    return PayoutMethodRuleConfig(
      useGlobalStrategy: false,
      payoutCycle: _config.payoutCycle,
      minPayoutAmount: _config.minPayoutAmount,
      autoPayout: _config.autoPayout,
    );
  }

  void _updatePayoutRule(String method, PayoutMethodRuleConfig rule) {
    final next = Map<String, PayoutMethodRuleConfig>.of(
      _config.payoutMethodRules,
    );
    next[method] = rule;
    setState(() {
      _config = _config.copyWith(payoutMethodRules: next);
    });
  }

  void _save() {
    switch (widget.strategy) {
      case _PaymentStrategy.collection:
        if (_config.enabledMethods.isEmpty) {
          showAccountToast(context, '请至少启用一种收款方式');
          return;
        }
        if (_config.minRechargeAmount > _config.maxRechargeAmount) {
          showAccountToast(context, '单笔最低收款不能高于单笔最高收款');
          return;
        }
        for (final entry in _config.collectionMethodRules.entries) {
          if (!entry.value.useGlobalStrategy &&
              entry.value.minRechargeAmount > entry.value.maxRechargeAmount) {
            showAccountToast(context, '${entry.key}的单笔最低收款不能高于单笔最高收款');
            return;
          }
        }
        break;
      case _PaymentStrategy.payout:
        if (_config.payoutMethods.isEmpty) {
          showAccountToast(context, '请至少启用一种付款方式');
          return;
        }
        break;
    }
    widget.store.billingStore.updatePaymentRules(_config);
    showAccountToast(context, '$_title已保存');
  }
}
