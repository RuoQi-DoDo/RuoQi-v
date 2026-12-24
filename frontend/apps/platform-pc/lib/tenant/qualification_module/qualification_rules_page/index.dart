import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_rules.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

/// 资质规则（运营后台）——统一配置资质审核、材料要求和应用准入约束。
class QualificationRulesPage extends StatelessWidget {
  const QualificationRulesPage({super.key, this.store});

  final OperationsStore? store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('资质规则')),
      body: QualificationRulesBody(store: store),
    );
  }
}

class QualificationRulesBody extends StatefulWidget {
  const QualificationRulesBody({super.key, this.store});

  final OperationsStore? store;

  @override
  State<QualificationRulesBody> createState() => _QualificationRulesBodyState();
}

class _QualificationRulesBodyState extends State<QualificationRulesBody> {
  late OperationsStore _store;
  late bool _ownsStore;
  late QualificationRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _ownsStore = widget.store == null;
    _store = widget.store ?? OperationsStore();
    _config = _store.qualificationRules;
  }

  @override
  void didUpdateWidget(covariant QualificationRulesBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.store != widget.store) {
      if (_ownsStore) _store.dispose();
      _ownsStore = widget.store == null;
      _store = widget.store ?? OperationsStore();
      _config = _store.qualificationRules;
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
            title: '资质规则',
            description: '统一配置企业资质审核、材料要求、有效期预警和应用启用约束，可同时应用到多个应用。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleApplicationPanel(
            keyPrefix: 'qualification-rule-app',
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
                  title: '审核与复用',
                  description: '控制资质提交后的审核流程以及跨应用复用方式。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('qualification-rule-review'),
                  title: '企业资质必须经过平台审核',
                  subtitle: '审核通过前资质保持待审状态，不能用于应用准入。',
                  value: _config.requireReview,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireReview: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('qualification-rule-reuse'),
                  title: '已通过资质可复用到多个应用',
                  subtitle: '同一企业主体通过一次审核后，可用于多个客户应用的准入申请。',
                  value: _config.allowReuseApproved,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(allowReuseApproved: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('qualification-rule-block-unapproved'),
                  title: '未通过资质禁止启用关联应用',
                  subtitle: '客户应用关联的资质未通过或已过期时，不允许启用。',
                  value: _config.blockUnapprovedApplications,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(
                      blockUnapprovedApplications: value,
                    );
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
                  title: '材料与有效期',
                  description: '规定提交资质时必须提供的材料和到期预警窗口。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('qualification-rule-license'),
                  title: '必须上传营业执照',
                  subtitle: '企业注册证明清晰且主体名称、注册编号与填写信息一致。',
                  value: _config.requireCorporateLicense,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireCorporateLicense: value);
                  }),
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('qualification-rule-legal-id'),
                  title: '必须上传法定代表人证件',
                  subtitle: '需要提交证件正反面并确保证件在有效期内。',
                  value: _config.requireLegalId,
                  onChanged: (value) => setState(() {
                    _config = _config.copyWith(requireLegalId: value);
                  }),
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey(
                      'qualification-rule-warning-${_config.expiryWarningDays}',
                    ),
                    initialValue: _config.expiryWarningDays,
                    decoration: const InputDecoration(labelText: '证件到期预警'),
                    items: [
                      for (final days in const [30, 60, 90])
                        DropdownMenuItem(
                          value: days,
                          child: Text('到期前 $days 天'),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() {
                          _config = _config.copyWith(expiryWarningDays: value);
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
            resetKey: const ValueKey('qualification-rules-reset'),
            saveKey: const ValueKey('qualification-rules-save'),
            onReset: () => setState(() => _config = _store.qualificationRules),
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
    _store.updateQualificationRules(_config);
    showAccountToast(context, '资质规则已保存');
  }
}
