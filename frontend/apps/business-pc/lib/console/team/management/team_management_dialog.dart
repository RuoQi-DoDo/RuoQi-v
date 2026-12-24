// 团队管理工作区弹窗。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../bootstrap/data_source.dart';
import '../../catalog/data/console_catalog.dart';
import '../../catalog/widgets/console_app_dialog.dart';
import '../../workspace_store.dart';
import '../models/team_models.dart';
import 'team_management_page.dart';

const teamManagementRouteId = 'team-manage';

class TeamManagementDialog {
  const TeamManagementDialog._();

  static Future<void> show(
    BuildContext context, {
    BusinessConsoleStore? consoleStore,
    int initialTeamIndex = 0,
  }) {
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => _TeamManagementDialogView(
        parentContext: context,
        consoleStore: consoleStore,
        initialTeamIndex: initialTeamIndex,
      ),
    );
  }
}

class _TeamManagementDialogView extends StatefulWidget {
  const _TeamManagementDialogView({
    required this.parentContext,
    this.consoleStore,
    this.initialTeamIndex = 0,
  });

  final BuildContext parentContext;
  final BusinessConsoleStore? consoleStore;
  final int initialTeamIndex;

  @override
  State<_TeamManagementDialogView> createState() =>
      _TeamManagementDialogViewState();
}

class _TeamManagementDialogViewState extends State<_TeamManagementDialogView> {
  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: '团队管理',
            brandLabel: 'RuoQi-Business',
            exitTooltip: '返回团队列表',
            appLabels: [
              for (final app in businessConsoleApps) app.title,
              teamManagementLabel,
            ],
            selectedAppIndex: businessConsoleApps.length,
            onAppSelected: _selectApp,
            onExit: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: RuoQiDataSourceGate(
              domainId: BusinessDataDomain.console.id,
              child: TeamManagementPage(
                consoleStore: widget.consoleStore,
                initialTeamIndex: widget.initialTeamIndex,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectApp(int index) {
    if (index >= businessConsoleApps.length) return;
    final parentContext = widget.parentContext;
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!parentContext.mounted) return;
      ConsoleAppDialog.show(
        parentContext,
        apps: businessConsoleApps,
        initialIndex: index,
        onTeamManagementSelected: () {
          if (parentContext.mounted) {
            TeamManagementDialog.show(
              parentContext,
              consoleStore: widget.consoleStore,
              initialTeamIndex: widget.initialTeamIndex,
            );
          }
        },
      );
    });
  }
}

/// URL 路由模式下的团队管理工作区。
class TeamManagementRoutePage extends StatelessWidget {
  const TeamManagementRoutePage({
    super.key,
    required this.initialTab,
    required this.initialTeamIndex,
    required this.onTabSelected,
    required this.onTeamSelected,
    required this.onAppSelected,
    required this.onExit,
    this.consoleStore,
  });

  final int initialTab;
  final int initialTeamIndex;
  final ValueChanged<int> onTabSelected;
  final ValueChanged<TeamItem> onTeamSelected;
  final ValueChanged<int> onAppSelected;
  final VoidCallback onExit;
  final BusinessConsoleStore? consoleStore;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: '团队管理',
            brandLabel: 'RuoQi-Business',
            exitTooltip: '返回团队列表',
            appLabels: [
              for (final app in businessConsoleApps) app.title,
              teamManagementLabel,
            ],
            selectedAppIndex: businessConsoleApps.length,
            onAppSelected: (index) {
              onAppSelected(index);
            },
            onExit: onExit,
          ),
          Expanded(
            child: RuoQiDataSourceGate(
              domainId: BusinessDataDomain.console.id,
              child: TeamManagementPage(
                key: ValueKey('$initialTab-$initialTeamIndex'),
                initialTab: initialTab,
                initialTeamIndex: initialTeamIndex,
                onTabSelected: onTabSelected,
                onTeamSelected: onTeamSelected,
                consoleStore: consoleStore,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
