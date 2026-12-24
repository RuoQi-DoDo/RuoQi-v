// 工作区：租户参与的应用与项目。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../account_widgets.dart';
import '../catalog/data/console_catalog.dart';
import '../catalog/models/console_entry.dart';
import '../catalog/widgets/console_app_dialog.dart';
import '../catalog/widgets/console_entry_card.dart';
import '../team/management/team_management_dialog.dart';
import '../workspace_store.dart';
import 'widgets/application_records_view.dart';

class ParticipationPage extends StatefulWidget {
  const ParticipationPage({
    super.key,
    required this.consoleStore,
    this.footer,
    this.onOpenApp,
  });

  final BusinessConsoleStore consoleStore;

  /// 页面底部附加信息。
  final Widget? footer;

  /// URL 路由模式下打开应用；为空时使用内置弹窗。
  final ValueChanged<ConsoleAppEntry>? onOpenApp;

  @override
  State<ParticipationPage> createState() => _ParticipationPageState();
}

class _ParticipationPageState extends State<ParticipationPage> {
  late final List<ProjectEntry> _projects = List.of(initialProjectEntries);
  String _filter = '全部';
  bool _showApplicationRecords = false;

  List<ProjectEntry> get _visibleProjects {
    return switch (_filter) {
      '已授权' => _projects.where((project) => project.authorized).toList(),
      '待授权' => _projects.where((project) => !project.authorized).toList(),
      '异常' => _projects.where((project) => project.locked).toList(),
      _ => _projects,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_showApplicationRecords) {
      return ApplicationRecordsView(
        records: widget.consoleStore.applications,
        onBack: () => setState(() => _showApplicationRecords = false),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AccountPageHeader(
            title: '工作台',
            description:
                '可以把不同场景的用户划分在不同的项目，每个项目下拥有自己的用户和应用，'
                '不同用户池之间的权限、应用、组织完全隔离。',
            actions: [
              TextButton(
                key: const ValueKey('open-application-records'),
                onPressed: () => setState(() => _showApplicationRecords = true),
                style: TextButton.styleFrom(
                  foregroundColor: context.accountPrimary,
                ),
                child: const Text('申请记录'),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.lg),
          Wrap(
            spacing: RuQiSpacing.xs,
            runSpacing: RuQiSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AccountMetric(
                label: '已授权',
                value: '10',
                selected: _filter == '已授权',
                onTap: () => setState(() => _filter = '已授权'),
              ),
              AccountMetric(
                label: '待授权',
                value: '1',
                selected: _filter == '待授权',
                onTap: () => setState(() => _filter = '待授权'),
              ),
              AccountMetric(
                label: '申请退出',
                value: '0',
                selected: _filter == '申请退出',
                onTap: () => setState(() => _filter = '申请退出'),
              ),
              AccountMetric(
                label: '已过期',
                value: '0',
                selected: _filter == '已过期',
                onTap: () => setState(() => _filter = '已过期'),
              ),
              AccountMetric(
                label: '已拒绝',
                value: '0',
                selected: _filter == '已拒绝',
                onTap: () => setState(() => _filter = '已拒绝'),
              ),
              AccountMetric(
                label: '异常',
                value: '1',
                selected: _filter == '异常',
                onTap: () => setState(() => _filter = '异常'),
              ),
              if (_filter != '全部')
                TextButton(
                  onPressed: () => setState(() => _filter = '全部'),
                  child: const Text('重置'),
                ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          if (_visibleProjects.isEmpty && businessConsoleApps.isEmpty)
            const AccountPanel(
              padding: EdgeInsets.zero,
              child: AccountEmptyState(
                icon: Icons.layers_outlined,
                title: '没有符合条件的项目',
                description: '调整上方筛选条件后重试。',
              ),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 1180
                    ? 3
                    : constraints.maxWidth >= 760
                    ? 2
                    : 1;
                const gap = RuQiSpacing.md;
                final cardWidth =
                    (constraints.maxWidth - gap * (columns - 1)) / columns;
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  crossAxisAlignment: WrapCrossAlignment.start,
                  children: [
                    for (final (index, app) in businessConsoleApps.indexed)
                      SizedBox(
                        width: cardWidth,
                        child: ConsoleEntryCard(
                          entry: app,
                          onOpen: () => _openConsoleApp(context, index),
                          onAction: (action) => showAccountToast(
                            context,
                            '${app.title} · $action',
                          ),
                        ),
                      ),
                    for (final project in _visibleProjects)
                      SizedBox(
                        width: cardWidth,
                        child: ConsoleEntryCard(
                          entry: project,
                          onOpen: () => _openProject(context, project),
                          onAction: (action) =>
                              _handleProjectAction(context, project, action),
                        ),
                      ),
                  ],
                );
              },
            ),
          const SizedBox(height: RuQiSpacing.xl),
          AccountPanel(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: context.accountPrimary,
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Expanded(
                  child: Text(
                    '项目之间彼此隔离。切换项目后，用户、应用、团队和组织数据会同步切换；'
                    '账号仍使用同一个 AmieMall 主账号登录。',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: accountMuted(context), height: 1.6),
                  ),
                ),
              ],
            ),
          ),
          if (widget.footer case final footer?) ...[
            const SizedBox(height: RuQiSpacing.xl),
            footer,
          ],
        ],
      ),
    );
  }

  void _openConsoleApp(BuildContext context, int initialIndex) {
    final onOpenApp = widget.onOpenApp;
    if (onOpenApp != null) {
      onOpenApp(businessConsoleApps[initialIndex]);
      return;
    }
    ConsoleAppDialog.show(
      context,
      apps: businessConsoleApps,
      initialIndex: initialIndex,
      onTeamManagementSelected: () => TeamManagementDialog.show(context),
    );
  }

  void _openProject(BuildContext context, ProjectEntry project) {
    if (project.locked) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('项目暂不可用'),
          content: Text(
            project.authorized ? '当前项目已被平台锁定，请联系团队管理员。' : '项目正在等待授权，授权完成后即可进入。',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('知道了'),
            ),
          ],
        ),
      );
      return;
    }
    showAccountToast(context, '进入项目：${project.title}');
  }

  void _handleProjectAction(
    BuildContext context,
    ProjectEntry project,
    String action,
  ) {
    showAccountToast(context, '${project.title} · $action');
  }
}
