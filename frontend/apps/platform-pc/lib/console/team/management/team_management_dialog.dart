// 团队管理工作区弹窗。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../../bootstrap/data_source.dart';
import 'team_management_page.dart';

class TeamManagementDialog {
  const TeamManagementDialog._();

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierColor: Theme.of(context).colorScheme.scrim,
      builder: (_) => const _TeamManagementDialogView(),
    );
  }
}

class _TeamManagementDialogView extends StatefulWidget {
  const _TeamManagementDialogView();

  @override
  State<_TeamManagementDialogView> createState() =>
      _TeamManagementDialogViewState();
}

class _TeamManagementDialogViewState extends State<_TeamManagementDialogView> {
  static const _applications = [
    'TospinoMall',
    'TosWMS',
    'TosERP',
    'TosDeliver',
  ];

  int _applicationIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: EdgeInsets.zero,
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          ConsoleTopBar(
            title: '团队管理',
            brandLabel: 'RuoQi-Platform',
            exitTooltip: '返回团队列表',
            appLabels: _applications,
            selectedAppIndex: _applicationIndex,
            onAppSelected: (index) {
              setState(() => _applicationIndex = index);
            },
            onExit: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: RuoQiDataSourceGate(
              domainId: PlatformDataDomain.console.id,
              child: const TeamManagementPage(),
            ),
          ),
        ],
      ),
    );
  }
}
