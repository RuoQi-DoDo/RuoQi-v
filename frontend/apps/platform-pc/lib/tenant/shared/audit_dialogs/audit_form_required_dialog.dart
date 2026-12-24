// 审核（原因/说明 必填，对应 驳回/拒绝）。
import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';

class AuditFormRequiredDialog extends StatefulWidget {
  const AuditFormRequiredDialog({
    super.key,
    this.subtitle,
    this.confirmLabel = '确定',
    this.onConfirm,
  });

  final String? subtitle;
  final String confirmLabel;
  final ValueChanged<String>? onConfirm;

  @override
  State<AuditFormRequiredDialog> createState() =>
      _AuditFormRequiredDialogState();
}

class _AuditFormRequiredDialogState extends State<AuditFormRequiredDialog> {
  final _controller = TextEditingController();
  String? _errorText;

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
                  Icons.radio_button_off_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                const Text('通过'),
                const SizedBox(width: RuQiSpacing.lg),
                Icon(
                  Icons.radio_button_checked_rounded,
                  size: 18,
                  color: theme.colorScheme.error,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                const Text('不通过'),
              ],
            ),
            const SizedBox(height: RuQiSpacing.lg),
            Text(
              '原因/说明(必)：',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Expanded(
              child: RuQiTextField(
                key: const ValueKey('audit-required-note'),
                controller: _controller,
                hintText: '请填写拒绝或驳回原因',
                errorText: _errorText,
                maxLines: 8,
                onChanged: (_) {
                  if (_errorText != null) setState(() => _errorText = null);
                },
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
                  key: const ValueKey('audit-required-confirm'),
                  onPressed: () {
                    final note = _controller.text.trim();
                    if (note.isEmpty) {
                      setState(() => _errorText = '请填写原因/说明');
                      return;
                    }
                    widget.onConfirm?.call(note);
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: theme.colorScheme.error,
                  ),
                  child: Text(widget.confirmLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
