import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_rules.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

/// 订阅规则（运营后台）——统一配置试用、续费、配额和审核要求。
class SubscriptionRulesPage extends StatelessWidget {
  const SubscriptionRulesPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('订阅规则')),
      body: SubscriptionRulesBody(store: store),
    );
  }
}

class SubscriptionRulesBody extends StatefulWidget {
  const SubscriptionRulesBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<SubscriptionRulesBody> createState() => _SubscriptionRulesBodyState();
}

class _SubscriptionRulesBodyState extends State<SubscriptionRulesBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  late SubscriptionRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _config = _store.subscriptionRules;
  }

  @override
  void didUpdateWidget(covariant SubscriptionRulesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _config = _store.subscriptionRules;
    }
  }

  @override
  void dispose() {
    if (_ownsStore) _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '订阅规则',
            description: '统一配置应用试用、自动续费、实例配额和变更/退订审核规则，并支持多应用范围。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleApplicationPanel(
            keyPrefix: 'subscription-rule-app',
            selectedIds: _config.applicationIds,
            onChanged: (value) => setState(() {
              _config = _config.copyWith(applicationIds: value);
            }),
            applications: _store.apps,
          ),
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '试用与续费',
                  description: '控制租户首次订阅时的试用和默认续费行为。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('subscription-rule-trial'),
                  title: '允许新订阅免费试用',
                  subtitle: '首次订阅所选应用时可开启免费试用期。',
                  value: _config.allowTrial,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(allowTrial: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('subscription-rule-auto-renew'),
                  title: '订阅默认开启自动续费',
                  subtitle: '开通订阅后默认自动续费，租户可单独关闭。',
                  value: _config.defaultAutoRenew,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(defaultAutoRenew: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Wrap(
                  spacing: RuQiSpacing.md,
                  runSpacing: RuQiSpacing.md,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(
                          'subscription-rule-trial-days-${_config.trialDays}',
                        ),
                        initialValue: _config.trialDays,
                        decoration: const InputDecoration(labelText: '默认试用天数'),
                        items: [
                          for (final days in const [7, 14, 30])
                            DropdownMenuItem(
                              value: days,
                              child: Text('$days 天'),
                            ),
                        ],
                        onChanged: _config.allowTrial
                            ? (value) {
                                if (value != null) {
                                  setState(() {
                                    _config = _config.copyWith(
                                      trialDays: value,
                                    );
                                  });
                                }
                              }
                            : null,
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(
                          'subscription-rule-max-instances-${_config.maxInstancesPerTenant}',
                        ),
                        initialValue: _config.maxInstancesPerTenant,
                        decoration: const InputDecoration(
                          labelText: '每租户每应用实例上限',
                        ),
                        items: [
                          for (final count in const [1, 2, 5, 10])
                            DropdownMenuItem(
                              value: count,
                              child: Text('$count 个'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _config = _config.copyWith(
                                maxInstancesPerTenant: value,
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
          const SizedBox(height: RuQiSpacing.md),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '变更与退订',
                  description: '规定套餐变更、退订审核和提前通知要求。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('subscription-rule-plan-review'),
                  title: '套餐变更需要平台审核',
                  subtitle: '租户升级或降级套餐时进入变更审核流程。',
                  value: _config.requirePlanChangeReview,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requirePlanChangeReview: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('subscription-rule-cancel-review'),
                  title: '退订申请需要平台审核',
                  subtitle: '关闭后退订申请会立即进入待生效状态。',
                  value: _config.requireCancelReview,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireCancelReview: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(
                      'subscription-rule-notice-${_config.cancelNoticeDays}',
                    ),
                    initialValue: _config.cancelNoticeDays,
                    decoration: const InputDecoration(labelText: '退订提前通知'),
                    items: [
                      for (final days in const [7, 14, 30])
                        DropdownMenuItem(
                          value: days,
                          child: Text('提前 $days 天'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _config = _config.copyWith(cancelNoticeDays: value);
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleActions(
            resetKey: const ValueKey('subscription-rules-reset'),
            saveKey: const ValueKey('subscription-rules-save'),
            onReset: () => setState(() => _config = _store.subscriptionRules),
            onSave: _save,
          ),
        ],
      ),
    );
  }

  void _save() {
    if (_config.applicationIds.isEmpty) {
      showAccountToast(context, '请至少选择一个适用应用');
      return;
    }
    _store.updateSubscriptionRules(_config);
    showAccountToast(context, '订阅规则已保存');
  }
}
