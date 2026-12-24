// 工作区：团队与应用动态列表。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({
    super.key,
    this.store,
    this.tenantName = defaultBusinessTenantName,
  });

  final ConsoleActivityStore? store;
  final String tenantName;

  @override
  Widget build(BuildContext context) {
    final activityStore = store ?? ConsoleActivityStore.shared;
    return ListenableBuilder(
      listenable: activityStore,
      builder: (context, _) {
        final entries = activityStore.entriesForTenant(tenantName);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountPageHeader(
                title: '动态',
                description: '查看当前租户的团队、任务、资质、应用和安全设置变更。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              AccountPanel(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (final (index, entry) in entries.indexed) ...[
                      AccountInfoRow(
                        key: ValueKey('activity-entry-${entry.id}'),
                        icon: entry.icon,
                        title: entry.title,
                        description: entry.description,
                        trailing: Text(
                          entry.time,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: accountMuted(context)),
                        ),
                      ),
                      if (index != entries.length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
