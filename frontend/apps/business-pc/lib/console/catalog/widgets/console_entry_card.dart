// 控制台应用目录的统一入口卡片。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../models/console_entry.dart';

const double consoleEntryCardHeight = 172;

class ConsoleEntryCard extends StatelessWidget {
  const ConsoleEntryCard({
    super.key,
    required this.entry,
    required this.onOpen,
    required this.onAction,
  });

  final ConsoleEntry entry;
  final VoidCallback onOpen;
  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = accountMuted(context);
    final statusColor = _toneColor(context, entry.status.tone);
    final noticeColor = _toneColor(context, entry.notice.tone);

    return SizedBox(
      height: consoleEntryCardHeight,
      child: AccountPanel(
        padding: EdgeInsets.zero,
        child: InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.all(RuQiSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: entry.accent.withValues(alpha: 0.11),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        entry.locked ? Icons.lock_outline_rounded : entry.icon,
                        color: entry.accent,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            entry.subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (entry.menuItems.isNotEmpty)
                      PopupMenuButton<String>(
                        tooltip: '${entry.title}操作',
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          color: muted,
                          size: 20,
                        ),
                        onSelected: onAction,
                        itemBuilder: (_) => [
                          for (final item in entry.menuItems)
                            PopupMenuItem(value: item, child: Text(item)),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        entry.tag,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    AccountStatusDot(
                      label: entry.status.label,
                      color: statusColor,
                    ),
                    const Spacer(),
                    Text(
                      entry.role,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted),
                    ),
                    const SizedBox(width: RuQiSpacing.xs),
                    AccountAvatar(label: entry.ownerLabel, size: 28),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                Container(
                  padding: const EdgeInsets.only(top: RuQiSpacing.sm),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: theme.colorScheme.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(entry.notice.icon, size: 15, color: noticeColor),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          entry.notice.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: noticeColor,
                          ),
                        ),
                      ),
                      Text(
                        '进入',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 17,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _toneColor(BuildContext context, ConsoleEntryTone tone) {
    return switch (tone) {
      ConsoleEntryTone.neutral => accountMuted(context),
      ConsoleEntryTone.success => accountGreen,
      ConsoleEntryTone.warning => accountOrange,
      ConsoleEntryTone.error => Theme.of(context).colorScheme.error,
    };
  }
}
