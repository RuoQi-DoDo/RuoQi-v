// 控制台业务应用的统一弹窗壳。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../bootstrap/data_source.dart';
import '../data/console_catalog.dart';
import '../models/console_entry.dart';

const businessConsoleRouteId = 'apps';

class ConsoleAppDialog {
  const ConsoleAppDialog._();

  static Future<void> show(
    BuildContext context, {
    required List<ConsoleAppEntry> apps,
    required int initialIndex,
    VoidCallback? onTeamManagementSelected,
  }) {
    assert(apps.isNotEmpty);
    assert(initialIndex >= 0 && initialIndex < apps.length);
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => _ConsoleAppDialogView(
        apps: apps,
        initialIndex: initialIndex,
        onTeamManagementSelected: onTeamManagementSelected,
      ),
    );
  }
}

class _ConsoleAppDialogView extends StatefulWidget {
  const _ConsoleAppDialogView({
    required this.apps,
    required this.initialIndex,
    this.onTeamManagementSelected,
  });

  final List<ConsoleAppEntry> apps;
  final int initialIndex;
  final VoidCallback? onTeamManagementSelected;

  @override
  State<_ConsoleAppDialogView> createState() => _ConsoleAppDialogViewState();
}

class _ConsoleAppDialogViewState extends State<_ConsoleAppDialogView> {
  late int _index;

  ConsoleAppEntry get _app => widget.apps[_index];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final labels = [
      for (final app in widget.apps) app.title,
      if (widget.onTeamManagementSelected != null) teamManagementLabel,
    ];
    final canSwitch = labels.length > 1;
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: _app.dialogTitle,
            brandLabel: 'RuoQi-Business',
            exitTooltip: '返回我的订阅',
            appLabels: labels,
            selectedAppIndex: _index,
            onAppSelected: canSwitch ? _selectApp : null,
            onExit: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: RuoQiDataSourceGate(
              domainId: businessDataDomainForAppId(_app.id).id,
              child: KeyedSubtree(
                key: ValueKey(_app.id),
                child: _app.builder(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectApp(int index) {
    if (index == widget.apps.length &&
        widget.onTeamManagementSelected != null) {
      final openTeamManagement = widget.onTeamManagementSelected!;
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        openTeamManagement();
      });
      return;
    }
    setState(() => _index = index);
  }
}

/// URL 路由模式下的业务应用控制台页面。
class ConsoleAppRoutePage extends StatelessWidget {
  const ConsoleAppRoutePage({
    super.key,
    required this.initialIndex,
    required this.onAppSelected,
    required this.onTeamManagementSelected,
    required this.onExit,
  });

  final int initialIndex;
  final ValueChanged<int> onAppSelected;
  final VoidCallback onTeamManagementSelected;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final app = businessConsoleApps[initialIndex];
    final labels = [
      for (final item in businessConsoleApps) item.title,
      teamManagementLabel,
    ];
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: app.dialogTitle,
            brandLabel: 'RuoQi-Business',
            exitTooltip: '返回我的订阅',
            appLabels: labels,
            selectedAppIndex: initialIndex,
            onAppSelected: (index) {
              if (index == businessConsoleApps.length) {
                onTeamManagementSelected();
                return;
              }
              onAppSelected(index);
            },
            onExit: onExit,
          ),
          Expanded(
            child: RuoQiDataSourceGate(
              domainId: businessDataDomainForAppId(app.id).id,
              child: KeyedSubtree(key: ValueKey(app.id), child: app.builder()),
            ),
          ),
        ],
      ),
    );
  }
}
