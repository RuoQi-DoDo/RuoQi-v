import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

class PolicySwitchSpec {
  const PolicySwitchSpec(
    this.label,
    this.description, {
    this.initialValue = false,
  });

  final String label;
  final String description;
  final bool initialValue;
}

Future<void> showPolicySwitchesDialog(
  BuildContext context, {
  required String title,
  required List<PolicySwitchSpec> switches,
  String? notice,
}) {
  return showSystemSettingsPanel(
    context,
    title: title,
    child: _PolicySwitchesForm(switches: switches, notice: notice),
  );
}

class _PolicySwitchesForm extends StatefulWidget {
  const _PolicySwitchesForm({required this.switches, this.notice});

  final List<PolicySwitchSpec> switches;
  final String? notice;

  @override
  State<_PolicySwitchesForm> createState() => _PolicySwitchesFormState();
}

class _PolicySwitchesFormState extends State<_PolicySwitchesForm> {
  late final List<bool> _values;

  @override
  void initState() {
    super.initState();
    _values = [for (final item in widget.switches) item.initialValue];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < widget.switches.length; i++)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _values[i],
                    onChanged: (value) => setState(() => _values[i] = value),
                    title: Text(widget.switches[i].label),
                    subtitle: Text(
                      widget.switches[i].description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (widget.notice != null) ...[
                  const SizedBox(height: RuQiSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(RuQiSpacing.md),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: RuQiSpacing.xs),
                        Expanded(
                          child: Text(
                            widget.notice!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RuQiSpacing.lg,
            RuQiSpacing.sm,
            RuQiSpacing.lg,
            RuQiSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.tertiary(context),
                child: const Text('取消'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.primary(context),
                child: const Text('保存修改'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
