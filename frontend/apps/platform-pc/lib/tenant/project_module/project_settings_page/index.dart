import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_rules.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

const _appPermissionOptions = [
  ('应用查看', '允许查看应用概览、状态与基础运行信息'),
  ('成员访问', '允许团队成员进入应用并使用授权功能'),
  ('数据导出', '允许导出应用内的业务数据和操作记录'),
  ('集成配置', '允许配置服务端集成、Webhook 与访问密钥'),
];

/// 应用规则（运营后台）——统一配置应用创建、默认权限和风险控制。
class ProjectSettingsPage extends StatelessWidget {
  const ProjectSettingsPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('应用规则')),
      body: ProjectSettingsBody(store: store),
    );
  }
}

class ProjectSettingsBody extends StatefulWidget {
  const ProjectSettingsBody({super.key, this.store, this.initialAppId});

  final OperationsStore? store;
  final String? initialAppId;

  @override
  State<ProjectSettingsBody> createState() => _ProjectSettingsBodyState();
}

class _ProjectSettingsBodyState extends State<ProjectSettingsBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  late ApplicationRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _config = _initialConfig();
  }

  @override
  void didUpdateWidget(covariant ProjectSettingsBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store ||
        oldWidget.initialAppId != widget.initialAppId) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _config = _initialConfig();
    }
  }

  ApplicationRuleConfig _initialConfig() {
    final config = _store.applicationRules;
    final initialAppId = widget.initialAppId;
    if (initialAppId == null ||
        !_store.apps.any((app) => app.id == initialAppId)) {
      return config;
    }
    return config.copyWith(applicationIds: {initialAppId});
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
            title: '应用规则',
            description: '统一配置客户应用创建、默认访问权限和风险控制，可同时应用到多个客户应用。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleApplicationPanel(
            keyPrefix: 'project-rule-app',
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
                  title: '创建与运行',
                  description: '控制客户创建应用时的命名、状态和权限边界。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('project-rule-lowercase-key'),
                  title: '应用 Key 必须使用小写标识',
                  subtitle: '仅允许小写字母、数字和连字符，避免跨端识别不一致。',
                  value: _config.requireLowercaseKey,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireLowercaseKey: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('project-rule-customer-create'),
                  title: '允许客户自建应用',
                  subtitle: '开启后客户可在业务端提交自建应用，并受平台准入规则约束。',
                  value: _config.allowCustomerCreatedApps,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(allowCustomerCreatedApps: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(
                      'project-rule-default-status-${_config.defaultStatus}',
                    ),
                    initialValue: _config.defaultStatus,
                    decoration: const InputDecoration(labelText: '新建应用默认状态'),
                    items: [
                      for (final status in const ['运行中', '已停用'])
                        DropdownMenuItem(value: status, child: Text(status)),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _config = _config.copyWith(defaultStatus: value);
                        });
                      }
                    },
                  ),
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
                  title: '默认访问权限',
                  description: '新建应用时默认授予的访问能力，可按业务需要调整。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                for (final permission in _appPermissionOptions)
                  Material(
                    type: MaterialType.transparency,
                    child: CheckboxListTile(
                      key: ValueKey('project-rule-permission-${permission.$1}'),
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(permission.$1),
                      subtitle: Text(permission.$2),
                      value: _config.defaultPermissions.contains(permission.$1),
                      onChanged: (checked) {
                        final next = Set<String>.of(_config.defaultPermissions);
                        if (checked == true) {
                          next.add(permission.$1);
                        } else {
                          next.remove(permission.$1);
                        }
                        setState(() {
                          _config = _config.copyWith(
                            defaultPermissions: Set.unmodifiable(next),
                          );
                        });
                      },
                    ),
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
                  title: '风险控制',
                  description: '限制高风险权限和未授权应用状态。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('project-rule-high-risk'),
                  title: '高风险权限需要平台确认',
                  subtitle: '数据导出、集成配置等权限必须经过平台审核后生效。',
                  value: _config.approveHighRiskPermissions,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(
                      approveHighRiskPermissions: value,
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleActions(
            resetKey: const ValueKey('project-rules-reset'),
            saveKey: const ValueKey('project-rules-save'),
            onReset: () => setState(() => _config = _store.applicationRules),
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
    _store.updateApplicationRules(_config);
    showAccountToast(context, '应用规则已保存');
  }
}
