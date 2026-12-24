import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_rules.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

/// 团队规则（运营后台）——统一配置团队角色、邀请、成员上限和应用授权策略。
class TeamSettingsPage extends StatelessWidget {
  const TeamSettingsPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('团队规则')),
      body: TeamSettingsBody(store: store),
    );
  }
}

class TeamSettingsBody extends StatefulWidget {
  const TeamSettingsBody({super.key, this.store, this.initialTeamId});

  final OperationsStore? store;

  /// 保留团队列表快捷入口的兼容参数；团队规则现已统一为租户级策略。
  final String? initialTeamId;

  @override
  State<TeamSettingsBody> createState() => _TeamSettingsBodyState();
}

class _TeamSettingsBodyState extends State<TeamSettingsBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  late TeamRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _config = _store.teamRules;
  }

  @override
  void didUpdateWidget(covariant TeamSettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _config = _store.teamRules;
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
            title: '团队规则',
            description: '统一配置团队默认角色、邀请有效期、成员配额和应用授权边界，并支持多应用范围。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleApplicationPanel(
            keyPrefix: 'team-rule-app',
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
                  title: '成员与邀请',
                  description: '控制团队创建、邀请链接和成员加入方式。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                const SizedBox(height: RuQiSpacing.md),
                Wrap(
                  spacing: RuQiSpacing.md,
                  runSpacing: RuQiSpacing.md,
                  children: [
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<String>(
                        key: ValueKey(
                          'team-rule-default-role-${_config.defaultRole}',
                        ),
                        initialValue: _config.defaultRole,
                        decoration: const InputDecoration(labelText: '默认成员角色'),
                        items: [
                          for (final role in const ['管理员', '成员', '访客'])
                            DropdownMenuItem(value: role, child: Text(role)),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _config = _config.copyWith(defaultRole: value);
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(
                          'team-rule-invite-${_config.inviteExpiryDays}',
                        ),
                        initialValue: _config.inviteExpiryDays,
                        decoration: const InputDecoration(labelText: '邀请链接有效期'),
                        items: [
                          for (final days in const [1, 7, 30])
                            DropdownMenuItem(
                              value: days,
                              child: Text('$days 天'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _config = _config.copyWith(
                                inviteExpiryDays: value,
                              );
                            });
                          }
                        },
                      ),
                    ),
                    SizedBox(
                      width: 240,
                      child: DropdownButtonFormField<int>(
                        key: ValueKey(
                          'team-rule-max-members-${_config.maxMembers}',
                        ),
                        initialValue: _config.maxMembers,
                        decoration: const InputDecoration(labelText: '单团队成员上限'),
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
                const SizedBox(height: RuQiSpacing.md),
                OperationsRuleSwitch(
                  key: const ValueKey('team-rule-allow-join'),
                  title: '允许成员提交加入申请',
                  subtitle: '关闭后只能通过管理员发送的邀请链接加入团队。',
                  value: _config.allowJoinRequests,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(allowJoinRequests: value);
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
                  title: '权限与安全',
                  description: '控制管理员安全要求和团队应用授权能力。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('team-rule-require-mfa'),
                  title: '管理员必须启用多因素认证',
                  subtitle: '团队所有者与管理员登录时必须完成 MFA 校验。',
                  value: _config.requireAdminMfa,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireAdminMfa: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('team-rule-grant-app'),
                  title: '允许团队管理员授予应用权限',
                  subtitle: '关闭后团队成员只能由平台运营分配业务端应用访问权限。',
                  value: _config.allowGrantApplicationPermissions,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(
                      allowGrantApplicationPermissions: value,
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleActions(
            resetKey: const ValueKey('team-rules-reset'),
            saveKey: const ValueKey('team-rules-save'),
            onReset: () => setState(() => _config = _store.teamRules),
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
    _store.updateTeamRules(_config);
    showAccountToast(context, '团队规则已保存');
  }
}
