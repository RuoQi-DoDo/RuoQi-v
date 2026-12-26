import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../console/account_widgets.dart';
import '../../operations_store.dart';
import '../../shared/operations_rule_widgets.dart';

/// 开票策略（运营后台）——配置开票审核、开票周期与可选开票类型。
class InvoiceRulesPage extends StatelessWidget {
  const InvoiceRulesPage({super.key, required this.store});

  final OperationsStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('开票策略')),
      body: InvoiceRulesBody(store: store),
    );
  }
}

/// 开票策略正文（供商业运营控制台内嵌展示）。
class InvoiceRulesBody extends StatefulWidget {
  const InvoiceRulesBody({super.key, required this.store});

  final OperationsStore store;

  @override
  State<InvoiceRulesBody> createState() => _InvoiceRulesBodyState();
}

class _InvoiceRulesBodyState extends State<InvoiceRulesBody> {
  late InvoiceRuleConfig _config;

  @override
  void initState() {
    super.initState();
    _config = widget.store.billingStore.invoiceRules;
  }

  @override
  Widget build(BuildContext context) {
    final dayOptions = <int>{
      ...const [3, 5, 7, 10, 15],
      _config.processingDays,
    }.toList()..sort();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountPageHeader(
            title: '开票策略',
            description: '统一配置开票审核流程、开票周期和可选开票类型，规则即时作用于租户端与商业运营端的开票申请。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          AccountPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AccountSectionTitle(
                  title: '审核与周期',
                  description: '控制开票申请是否进入开票审核队列，以及邮件送达的预计周期。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('invoice-rule-review'),
                  title: '开票申请须经平台审核',
                  subtitle: '开启后申请进入待审核队列；关闭后提交即自动进入开票流程。',
                  value: _config.requireReview,
                  onChanged: (value) {
                    setState(() {
                      _config = _config.copyWith(requireReview: value);
                    });
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                SizedBox(
                  width: 280,
                  child: InputDecorator(
                    key: const ValueKey('invoice-rule-processing-days'),
                    decoration: const InputDecoration(labelText: '开票周期'),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: _config.processingDays,
                        isDense: true,
                        isExpanded: true,
                        items: [
                          for (final days in dayOptions)
                            DropdownMenuItem(
                              value: days,
                              child: Text('$days 个工作日'),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _config = _config.copyWith(processingDays: value);
                            });
                          }
                        },
                      ),
                    ),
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
                  title: '可选开票类型',
                  description: '关闭后，开票记录页的申请开票子视图将隐藏对应选项，商业运营端同样受此约束。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('invoice-rule-special'),
                  title: '允许增值税专用发票',
                  subtitle: '关闭后租户与商业运营端均只能申请增值税普通发票。',
                  value: _config.allowSpecialInvoice,
                  onChanged: (value) {
                    setState(() {
                      _config = _config.copyWith(allowSpecialInvoice: value);
                    });
                  },
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('invoice-rule-personal'),
                  title: '允许个人抬头',
                  subtitle: '关闭后发票抬头类型只能选择企业。',
                  value: _config.allowPersonalTitle,
                  onChanged: (value) {
                    setState(() {
                      _config = _config.copyWith(allowPersonalTitle: value);
                    });
                  },
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('invoice-rule-consumption'),
                  title: '允许按消耗金额开票',
                  subtitle: '关闭后仅支持按充值金额计算可开票金额。',
                  value: _config.allowConsumptionMode,
                  onChanged: (value) {
                    setState(() {
                      _config = _config.copyWith(allowConsumptionMode: value);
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
                  title: '抬头与提交',
                  description: '控制企业抬头信息一致性要求以及提交后的修改规则。',
                ),
                const SizedBox(height: RuQiSpacing.sm),
                const Divider(height: 1),
                OperationsRuleSwitch(
                  key: const ValueKey('invoice-rule-company-verified'),
                  title: '企业抬头需与实名认证信息一致',
                  subtitle: '开启后，企业用户的发票抬头必须与实名认证主体一致。',
                  value: _config.requireCompanyTitleVerified,
                  onChanged: (value) {
                    setState(() {
                      _config = _config.copyWith(
                        requireCompanyTitleVerified: value,
                      );
                    });
                  },
                ),
                OperationsRuleSwitch(
                  key: const ValueKey('invoice-rule-lock'),
                  title: '开票信息提交后不可修改',
                  subtitle: '关闭后租户可联系平台运营修改提交的开票信息。',
                  value: _config.lockAfterSubmit,
                  onChanged: (value) {
                    setState(() {
                      _config = _config.copyWith(lockAfterSubmit: value);
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          OperationsRuleActions(
            resetKey: const ValueKey('invoice-rules-reset'),
            saveKey: const ValueKey('invoice-rules-save'),
            onReset: () => setState(() {
              _config = widget.store.billingStore.invoiceRules;
            }),
            onSave: _save,
          ),
        ],
      ),
    );
  }

  void _save() {
    widget.store.billingStore.updateInvoiceRules(_config);
    showAccountToast(context, '开票策略已保存');
  }
}
