// 审核（原因/说明 选填，对应 通过）。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

class AuditFormOptionalDialog extends StatefulWidget {
  const AuditFormOptionalDialog({super.key, this.subtitle, this.onConfirm});

  final String? subtitle;
  final ValueChanged<String>? onConfirm;

  @override
  State<AuditFormOptionalDialog> createState() =>
      _AuditFormOptionalDialogState();
}

class _AuditFormOptionalDialogState extends State<AuditFormOptionalDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 700,
      height: 600,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '审核\n',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (widget.subtitle?.isNotEmpty == true) ...[
              const SizedBox(height: RuQiSpacing.xs),
              Text(
                widget.subtitle!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: RuQiSpacing.lg),
            Text(
              '审核结果：',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Row(
              children: [
                Icon(
                  Icons.radio_button_checked_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                const Text('通过'),
                const SizedBox(width: RuQiSpacing.lg),
                Icon(
                  Icons.radio_button_off_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                const Text('不通过'),
              ],
            ),
            const SizedBox(height: RuQiSpacing.lg),
            Text(
              '原因/说明(选)：',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Expanded(
              child: RuQiTextField(
                key: const ValueKey('audit-optional-note'),
                controller: _controller,
                hintText: '可填写通过说明或内部备注',
                maxLines: 8,
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: RuQiSpacing.xs),
                FilledButton(
                  key: const ValueKey('audit-optional-confirm'),
                  onPressed: () {
                    widget.onConfirm?.call(_controller.text.trim());
                    Navigator.of(context).pop();
                  },
                  child: const Text('确定'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
