import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';

/// 应用市场-市场规则子视图。
class MarketRulesView extends StatefulWidget {
  const MarketRulesView({super.key, this.store, this.onBack});

  final TenantApplicationMarketStore? store;
  final VoidCallback? onBack;

  @override
  State<MarketRulesView> createState() => _MarketRulesViewState();
}

class _MarketRulesViewState extends State<MarketRulesView> {
  late TenantApplicationMarketRules _rules;

  TenantApplicationMarketStore get _store {
    return widget.store ?? TenantApplicationMarketStore.shared;
  }

  @override
  void initState() {
    super.initState();
    _rules = _store.rules;
  }

  void _save() {
    _store.updateRules(_rules);
    showAccountToast(context, '市场规则已保存');
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '市场规则',
            description: '统一约束应用域发布到应用市场的方式、访问边界和下架影响。',
            actions: [
              if (widget.onBack != null)
                AccountOutlineButton(
                  key: const ValueKey('market-rules-back'),
                  label: '返回应用市场',
                  icon: Icons.arrow_back_rounded,
                  onPressed: widget.onBack,
                ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '发布来源',
                  description: '应用市场只发布应用域，门户和客户端不直接进入市场。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                const _MarketRuleSwitch(
                  key: ValueKey('market-rule-domain-only'),
                  title: '市场商品必须关联应用域',
                  subtitle: '这是系统强制约束，不允许通过门户或客户端代替应用域发布。',
                  value: true,
                  onChanged: null,
                ),
                _MarketRuleSwitch(
                  key: const ValueKey('market-rule-active-domain'),
                  title: '仅允许启用中的应用域上架',
                  subtitle: '应用域停用或不可访问时，不能新增或重新启用市场发布项。',
                  value: _rules.requireActiveDomain,
                  onChanged: (value) {
                    setState(() {
                      _rules = _rules.copyWith(requireActiveDomain: value);
                    });
                  },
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
                  title: '访问与审核',
                  description: '按商品访问模式约束授权范围和准入审核。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                _MarketRuleSwitch(
                  key: const ValueKey('market-rule-auth-scopes'),
                  title: '用户授权商品必须配置授权范围',
                  subtitle: '业务端发起授权前，必须明确展示可读取或可操作的数据范围。',
                  value: _rules.requireAuthorizationScopes,
                  onChanged: (value) {
                    setState(() {
                      _rules = _rules.copyWith(
                        requireAuthorizationScopes: value,
                      );
                    });
                  },
                ),
                _MarketRuleSwitch(
                  key: const ValueKey('market-rule-qualification'),
                  title: '平台审核商品校验企业资质',
                  subtitle: 'TosWMS、TosERP、Tos 快递等平台审核型商品需先完成企业资质核验。',
                  value: _rules.requireQualificationReview,
                  onChanged: (value) {
                    setState(() {
                      _rules = _rules.copyWith(
                        requireQualificationReview: value,
                      );
                    });
                  },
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
                  title: '下架影响',
                  description: '控制商品下架后对现有租户和新订阅的影响。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                _MarketRuleSwitch(
                  key: const ValueKey('market-rule-unpublish-subscription'),
                  title: '下架后停止新订阅',
                  subtitle: '已订阅租户保留历史数据和现有权限，但不能再发起新的订阅申请。',
                  value: _rules.blockSubscriptionAfterUnpublish,
                  onChanged: (value) {
                    setState(() {
                      _rules = _rules.copyWith(
                        blockSubscriptionAfterUnpublish: value,
                      );
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          _MarketRuleActions(
            resetKey: const ValueKey('market-rules-reset'),
            saveKey: const ValueKey('market-rules-save'),
            onReset: () => setState(() => _rules = _store.rules),
            onSave: _save,
          ),
        ],
      ),
    );
  }
}

class _MarketRuleSwitch extends StatelessWidget {
  const _MarketRuleSwitch({
    super.key,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        subtitle: Text(subtitle),
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}

class _MarketRuleActions extends StatelessWidget {
  const _MarketRuleActions({
    required this.resetKey,
    required this.saveKey,
    required this.onReset,
    required this.onSave,
  });

  final Key resetKey;
  final Key saveKey;
  final VoidCallback onReset;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        OutlinedButton(
          key: resetKey,
          onPressed: onReset,
          child: const Text('还原'),
        ),
        const SizedBox(width: RuQiSpacing.sm),
        AccountPrimaryButton(key: saveKey, label: '保存规则', onPressed: onSave),
      ],
    );
  }
}
