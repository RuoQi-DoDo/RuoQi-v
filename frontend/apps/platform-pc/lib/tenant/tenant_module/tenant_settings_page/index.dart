import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_rules.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

/// 客户规则（运营后台）——统一配置租户开户、成员上限和登录会话策略。
class TenantSettingsPage extends StatelessWidget {
  const TenantSettingsPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('客户规则')),
      body: TenantSettingsBody(store: store),
    );
  }
}

class TenantSettingsBody extends StatefulWidget {
  const TenantSettingsBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<TenantSettingsBody> createState() => _TenantSettingsBodyState();
}

class _TenantSettingsBodyState extends State<TenantSettingsBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  late CustomerRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _config = _store.customerRules;
  }

  @override
  void didUpdateWidget(covariant TenantSettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _config = _store.customerRules;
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
            title: '客户规则',
            description: '统一配置客户开户、默认版本、成员规模和登录会话规则，可按多个应用分别生效。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleApplicationPanel(
            keyPrefix: 'tenant-rule-app',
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
                  title: '开户与成员',
                  description: '控制新租户开通流程和默认成员配额。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('tenant-rule-review'),
                  title: '新客户开户需要平台审核',
                  subtitle: '关闭后，客户提交开户信息并完成认证即可自动开通。',
                  value: _config.reviewNewCustomers,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(reviewNewCustomers: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Wrap(
                  spacing: RuQiSpacing.md,
                  runSpacing: RuQiSpacing.md,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(
                          'tenant-rule-plan-${_config.defaultPlan}',
                        ),
                        initialValue: _config.defaultPlan,
                        decoration: const InputDecoration(labelText: '新客户默认版本'),
                        items: [
                          for (final plan in const ['基础版', '专业版', '旗舰版'])
                            DropdownMenuItem(value: plan, child: Text(plan)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _config = _config.copyWith(defaultPlan: value);
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(
                          'tenant-rule-max-members-${_config.maxMembers}',
                        ),
                        initialValue: _config.maxMembers,
                        decoration: const InputDecoration(labelText: '单客户成员上限'),
                        items: [
                          for (final count in const [10, 20, 50, 100])
                            DropdownMenuItem(
                              value: count,
                              child: Text('$count 人'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _config = _config.copyWith(maxMembers: value);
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
                  title: '登录与会话',
                  description: '作用于所选业务端应用的租户管理员账号。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('tenant-rule-admin-mfa'),
                  title: '客户管理员必须启用多因素认证',
                  subtitle: '客户管理员、所有者登录时必须完成 MFA 校验。',
                  value: _config.requireAdminMfa,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireAdminMfa: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(
                      'tenant-rule-session-${_config.sessionHours}',
                    ),
                    initialValue: _config.sessionHours,
                    decoration: const InputDecoration(labelText: '登录会话有效期'),
                    items: [
                      for (final hours in const [2, 8, 24, 72])
                        DropdownMenuItem(
                          value: hours,
                          child: Text('$hours 小时'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _config = _config.copyWith(sessionHours: value);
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
            resetKey: const ValueKey('tenant-rules-reset'),
            saveKey: const ValueKey('tenant-rules-save'),
            onReset: () => setState(() => _config = _store.customerRules),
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
    _store.updateCustomerRules(_config);
    showAccountToast(context, '客户规则已保存');
  }
}
