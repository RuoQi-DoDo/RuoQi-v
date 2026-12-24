import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../console/account_widgets.dart';
import '../operations_store.dart';

/// 运营规则页的统一开关项，避免 ListTile 被装饰容器遮挡水波纹。
class OperationsRuleSwitch extends StatelessWidget {
  const OperationsRuleSwitch({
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

/// 规则适用范围：多选业务端应用。
class OperationsRuleApplicationPanel extends StatelessWidget {
  const OperationsRuleApplicationPanel({
    super.key,
    required this.keyPrefix,
    required this.selectedIds,
    required this.onChanged,
    required this.applications,
  });

  final String keyPrefix;
  final Set<String> selectedIds;
  final ValueChanged<Set<String>> onChanged;
  final List<OperationsApp> applications;

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountSectionTitle(
            title: '适用范围',
            description: selectedIds.isEmpty
                ? '尚未选择应用，保存前请至少选择一个业务端应用。'
                : '规则应用到已选择的 ${selectedIds.length} 个业务端应用。',
          ),
          const SizedBox(height: RuQiSpacing.md),
          ConsoleApplicationSelector(
            keyPrefix: keyPrefix,
            label: '适用应用',
            selectedIds: selectedIds,
            onChanged: onChanged,
            applications: [
              for (final app in applications)
                ConsoleCredentialApplication(id: app.id, name: app.name),
            ],
          ),
        ],
      ),
    );
  }
}

class OperationsRuleActions extends StatelessWidget {
  const OperationsRuleActions({
    super.key,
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
