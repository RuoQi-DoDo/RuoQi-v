import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';

/// 令牌规则（运营后台）——统一维护租户令牌申请、应用绑定与安全策略。
class TokenRulesPage extends StatelessWidget {
  const TokenRulesPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('令牌规则')),
      body: TokenRulesBody(store: store),
    );
  }
}

class TokenRulesBody extends StatefulWidget {
  const TokenRulesBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TokenRulesBody> createState() => _TokenRulesBodyState();
}

class _TokenRulesBodyState extends State<TokenRulesBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  late AccessCredentialPolicy _policy;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _policy = _store.credentialStore.policy;
  }

  @override
  void didUpdateWidget(covariant TokenRulesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _policy = _store.credentialStore.policy;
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
            title: '令牌规则',
            description: '统一配置租户应用令牌的审核要求、应用绑定、有效期和数量限制。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '申请与审核',
                  description: '控制业务端创建密钥后的审核与启用流程。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                _ruleSwitch(
                  key: const ValueKey('token-rule-require-review'),
                  title: const Text('租户创建令牌需要审核'),
                  subtitle: const Text('开启后，业务端创建的密钥先进入令牌审核，审核通过才可启用。'),
                  value: _policy.requireApprovalForCustomer,
                  onChanged: (value) => setState(() {
                    _policy = _policy.copyWith(
                      requireApprovalForCustomer: value,
                    );
                  }),
                ),
                _ruleSwitch(
                  key: const ValueKey('token-rule-restrict-high-risk'),
                  title: const Text('高风险权限需要平台确认'),
                  subtitle: const Text('包含写入或运营权限的令牌必须由平台确认权限范围。'),
                  value: _policy.restrictHighRiskScopes,
                  onChanged: (value) => setState(() {
                    _policy = _policy.copyWith(restrictHighRiskScopes: value);
                  }),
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
                  title: '应用与有效期',
                  description: '令牌必须归属业务端应用，并遵循统一的配额和有效期。',
                ),
                const SizedBox(height: RuQiSpacing.md),
                _ruleSwitch(
                  key: const ValueKey('token-rule-require-app'),
                  title: const Text('强制绑定业务端应用'),
                  subtitle: const Text('关闭后允许创建未关联应用的租户级令牌。'),
                  value: _policy.requireApplicationBinding,
                  onChanged: (value) => setState(() {
                    _policy = _policy.copyWith(
                      requireApplicationBinding: value,
                    );
                  }),
                ),
                _ruleSwitch(
                  key: const ValueKey('token-rule-allow-permanent'),
                  title: const Text('允许长期有效令牌'),
                  subtitle: const Text('关闭后租户只能创建带明确到期天数的令牌，不允许长期有效。'),
                  value: _policy.allowPermanentTokens,
                  onChanged: (value) => setState(() {
                    _policy = _policy.copyWith(allowPermanentTokens: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                Wrap(
                  spacing: RuQiSpacing.md,
                  runSpacing: RuQiSpacing.md,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: const ValueKey('token-rule-max-active'),
                        initialValue: _policy.maxActiveTokensPerApplication,
                        decoration: const InputDecoration(
                          labelText: '每应用有效令牌上限',
                        ),
                        items: [
                          for (final count in const [2, 3, 5, 10])
                            DropdownMenuItem(
                              value: count,
                              child: Text('$count 个'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _policy = _policy.copyWith(
                                maxActiveTokensPerApplication: value,
                              );
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: const ValueKey('token-rule-validity-days'),
                        initialValue: _policy.defaultValidityDays,
                        decoration: const InputDecoration(labelText: '默认有效期'),
                        items: [
                          for (final days in const [30, 60, 90, 180, 365])
                            DropdownMenuItem(
                              value: days,
                              child: Text('$days 天'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _policy = _policy.copyWith(
                                defaultValidityDays: value,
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
                  title: '安全约束',
                  description: '降低访问凭证泄露或越权访问的风险。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                _ruleSwitch(
                  key: const ValueKey('token-rule-require-ip'),
                  title: const Text('要求配置 IP 白名单'),
                  subtitle: const Text('开启后租户需在服务端配置允许访问的来源地址。'),
                  value: _policy.requireIpWhitelist,
                  onChanged: (value) => setState(() {
                    _policy = _policy.copyWith(requireIpWhitelist: value);
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                key: const ValueKey('token-rules-reset'),
                onPressed: () => setState(() {
                  _policy = _store.credentialStore.policy;
                }),
                child: const Text('还原'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              AccountPrimaryButton(
                key: const ValueKey('token-rules-save'),
                label: '保存规则',
                onPressed: () {
                  _store.updateApiTokenPolicy(_policy);
                  showAccountToast(context, '令牌规则已保存');
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ruleSwitch({
    required Key key,
    required Widget title,
    required Widget subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Material(
      type: MaterialType.transparency,
      child: SwitchListTile(
        key: key,
        contentPadding: EdgeInsets.zero,
        title: title,
        subtitle: subtitle,
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
