// 资质审核与订阅审核共用展示组件。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

Color reviewStatusColor(String status) {
  return switch (status) {
    '审核通过' => accountGreen,
    '审核未通过' => accountRed,
    '材料待补充' || '待准入审核' || '待资料审核' || '审核中' => accountOrange,
    _ => accountOrange,
  };
}

class ReviewMetricCard extends StatelessWidget {
  const ReviewMetricCard({
    super.key,
    required this.label,
    required this.value,
    required this.note,
    this.highlight = false,
  });

  final String label;
  final String value;
  final String note;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: 190,
      child: AccountPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: highlight ? context.accountPrimary : null,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              note,
              style: theme.textTheme.labelSmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewSectionPanel extends StatelessWidget {
  const ReviewSectionPanel({
    super.key,
    required this.title,
    required this.children,
    this.description,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountSectionTitle(title: title, description: description),
          const SizedBox(height: RuQiSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: RuQiSpacing.xs),
          ...children,
        ],
      ),
    );
  }
}

class ReviewDetailRow extends StatelessWidget {
  const ReviewDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: valueColor ?? theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ReviewListRow extends StatelessWidget {
  const ReviewListRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.description,
    required this.status,
    required this.onOpen,
    this.actionLabel,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String description;
  final String status;
  final VoidCallback onOpen;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RuQiSpacing.lg,
          vertical: 15,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(icon, color: iconColor, size: 21),
            ),
            const SizedBox(width: RuQiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: RuQiSpacing.sm,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      AccountStatusDot(
                        label: status,
                        color: reviewStatusColor(status),
                        filled: true,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountMuted(context),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountMuted(context),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.md),
            TextButton(
              onPressed: onOpen,
              child: Text(actionLabel ?? (status == '审核通过' ? '查看' : '审核')),
            ),
          ],
        ),
      ),
    );
  }
}

Future<String?> showReviewReasonDialog(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String label,
  required String hintText,
  String confirmLabel = '确认',
  bool danger = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _ReviewReasonDialog(
      title: title,
      subtitle: subtitle,
      label: label,
      hintText: hintText,
      confirmLabel: confirmLabel,
      danger: danger,
    ),
  );
}

class _ReviewReasonDialog extends StatefulWidget {
  const _ReviewReasonDialog({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.hintText,
    required this.confirmLabel,
    required this.danger,
  });

  final String title;
  final String subtitle;
  final String label;
  final String hintText;
  final String confirmLabel;
  final bool danger;

  @override
  State<_ReviewReasonDialog> createState() => _ReviewReasonDialogState();
}

class _ReviewReasonDialogState extends State<_ReviewReasonDialog> {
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
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 480,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            RuQiTextField(
              key: const ValueKey('review-reason-field'),
              controller: _controller,
              autofocus: true,
              label: widget.label,
              hintText: widget.hintText,
              maxLines: 3,
              errorText: _errorText,
              onChanged: (_) {
                if (_errorText != null) {
                  setState(() => _errorText = null);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {
            final value = _controller.text.trim();
            if (value.isEmpty) {
              setState(() => _errorText = '请填写${widget.label}');
              return;
            }
            Navigator.of(context).pop(value);
          },
          style: FilledButton.styleFrom(
            backgroundColor: widget.danger
                ? theme.colorScheme.error
                : context.accountPrimary,
          ),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
