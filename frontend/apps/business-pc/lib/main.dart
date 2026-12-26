import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'appearance.dart';
import 'bootstrap/data_source.dart';
import 'console/catalog/data/console_catalog.dart';
import 'console/catalog/models/console_entry.dart';
import 'console/catalog/widgets/console_app_dialog.dart';
import 'console/team/data/team_fixtures.dart';
import 'console/team/management/team_management_dialog.dart';
import 'console/team/management/team_management_page.dart';
import 'console/team/models/team_models.dart';
import 'console/workspace_store.dart';
import 'home_page.dart';

void main() {
  runApp(const BusinessApp());
}

class BusinessApp extends StatefulWidget {
  const BusinessApp({
    super.key,
    this.initialLocation,
    this.initialDataSource,
    this.enableDataSourceSwitcher,
  });

  /// 供深链接和路由测试指定初始位置。
  final String? initialLocation;

  /// 测试可显式指定初始数据源；默认读取 `--dart-define`。
  final RuoQiDataSourceSelection? initialDataSource;

  /// 为空时在 Debug 构建显示；Release / Profile 始终隐藏。
  final bool? enableDataSourceSwitcher;

  @override
  State<BusinessApp> createState() => _BusinessAppState();
}

class _BusinessAppState extends State<BusinessApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Color _accent = defaultAccentColor;
  late final ValueNotifier<(ThemeMode, Color)> _appearance;
  late GoRouter _router;
  late RuoQiDataSourceSelection _dataSource;
  late final QualificationStore _qualificationStore;
  late final BusinessConsoleStore _consoleStore;
  final _retiredRouters = <GoRouter>[];
  var _routerGeneration = 0;

  @override
  void initState() {
    super.initState();
    _appearance = ValueNotifier((_themeMode, _accent));
    _dataSource =
        widget.initialDataSource ?? businessDataSourceFromEnvironment();
    _qualificationStore = QualificationStore();
    _consoleStore = BusinessConsoleStore(
      qualificationStore: _qualificationStore,
    );
    _router = _createRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    for (final router in _retiredRouters) {
      router.dispose();
    }
    _appearance.dispose();
    _consoleStore.dispose();
    _qualificationStore.dispose();
    super.dispose();
  }

  bool get _showDataSourceSwitcher {
    return RuoQiDataSourceEnvironment.switchEnabled &&
        (widget.enableDataSourceSwitcher ?? true);
  }

  GoRouter _createRouter({String? initialLocation}) {
    return GoRouter(
      initialLocation:
          initialLocation ?? widget.initialLocation ?? '/business/workbench',
      redirect: (_, state) =>
          state.uri.path == '/' ? '/business/workbench' : null,
      routes: [
        GoRoute(
          path: '/business',
          redirect: (_, state) =>
              state.uri.path == '/business' ? '/business/workbench' : null,
          routes: [
            GoRoute(
              path: 'workbench',
              builder: (context, _) =>
                  _buildHome(context, BusinessConsoleSection.participation),
            ),
            GoRoute(
              path: 'invoice-apply',
              redirect: (_, _) => '/business/invoice-records?tab=apply',
            ),
            GoRoute(
              path: 'refund-management',
              redirect: (_, _) => '/business/receipt-billing',
            ),
            GoRoute(
              path: 'refund-apply',
              redirect: (_, _) => '/business/receipt-billing',
            ),
            GoRoute(
              path: 'refund-billing',
              redirect: (_, _) => '/business/receipt-billing',
            ),
            GoRoute(
              path: 'receipt-billing',
              redirect: (_, state) =>
                  state.uri.queryParameters.containsKey('apply')
                  ? '/business/receipt-billing'
                  : null,
              builder: (context, _) =>
                  _buildHome(context, BusinessConsoleSection.receiptBilling),
            ),
            GoRoute(
              path: 'invoice-records',
              builder: (context, state) => _buildHome(
                context,
                BusinessConsoleSection.invoiceRecords,
                invoiceInitialTab: state.uri.queryParameters['tab'] == 'apply'
                    ? InvoiceCenterTab.apply
                    : InvoiceCenterTab.records,
              ),
            ),
            for (final section in BusinessConsoleSection.values)
              if (section != BusinessConsoleSection.participation &&
                  section != BusinessConsoleSection.team &&
                  section != BusinessConsoleSection.invoiceRecords &&
                  section != BusinessConsoleSection.receiptBilling)
                GoRoute(
                  path: _sectionSegment(section),
                  builder: (context, _) => _buildHome(context, section),
                ),
            GoRoute(
              path: 'team',
              builder: (context, _) =>
                  _buildHome(context, BusinessConsoleSection.team),
            ),
            GoRoute(
              path: '$businessConsoleRouteId/:appId',
              redirect: (_, state) {
                final appId = state.pathParameters['appId'];
                final exists = businessConsoleApps.any(
                  (app) => app.id == appId,
                );
                return exists ? null : '/business/workbench';
              },
              pageBuilder: (context, state) {
                final appId = state.pathParameters['appId'];
                final index = businessConsoleApps.indexWhere(
                  (app) => app.id == appId,
                );
                return NoTransitionPage(
                  key: ValueKey(state.uri.toString()),
                  child: ConsoleAppRoutePage(
                    initialIndex: index,
                    onAppSelected: (nextIndex) {
                      context.go(
                        '/business/apps/'
                        '${businessConsoleApps[nextIndex].id}',
                      );
                    },
                    onTeamManagementSelected: () {
                      context.go(
                        '/business/team-manage/projects/'
                        '${_consoleStore.teams.first.id}',
                      );
                    },
                    onExit: () =>
                        _leaveRoute(context, fallback: '/business/workbench'),
                  ),
                );
              },
            ),
            GoRoute(
              path: '$teamManagementRouteId/:tab/:teamId',
              pageBuilder: (context, state) {
                final teamId = state.pathParameters['teamId'];
                final teams = _consoleStore.teams;
                final teamIndex = teams.indexWhere((team) => team.id == teamId);
                final safeTeamIndex = teamIndex < 0 ? 0 : teamIndex;
                final activeTeamId = teams.isEmpty
                    ? initialTeams.first.id
                    : teams[safeTeamIndex].id;
                final tab = teamManagementTabIndex(
                  state.pathParameters['tab'] ?? 'projects',
                );
                return NoTransitionPage(
                  key: ValueKey(state.uri.toString()),
                  child: TeamManagementRoutePage(
                    initialTab: tab,
                    initialTeamIndex: safeTeamIndex,
                    consoleStore: _consoleStore,
                    onTabSelected: (nextTab) {
                      context.go(
                        '/business/team-manage/'
                        '${teamManagementTabRouteId(nextTab)}/'
                        '$activeTeamId',
                      );
                    },
                    onTeamSelected: (team) {
                      context.go(
                        '/business/team-manage/'
                        '${teamManagementTabRouteId(tab)}/${team.id}',
                      );
                    },
                    onAppSelected: (index) {
                      if (index >= businessConsoleApps.length) return;
                      context.go(
                        '/business/apps/${businessConsoleApps[index].id}',
                      );
                    },
                    onExit: () =>
                        _leaveRoute(context, fallback: '/business/team'),
                  ),
                );
              },
            ),
          ],
        ),
      ],
      errorBuilder: (context, _) =>
          _buildHome(context, BusinessConsoleSection.participation),
    );
  }

  void _applyDataSource(RuoQiDataSourceSelection next, {bool force = false}) {
    if (!force && next == _dataSource) return;
    final currentLocation = _router.routerDelegate.currentConfiguration.uri
        .toString();
    final nextRouter = _createRouter(
      initialLocation: currentLocation.isEmpty ? null : currentLocation,
    );
    setState(() {
      _dataSource = next;
      _retiredRouters.add(_router);
      _router = nextRouter;
      _routerGeneration++;
    });
  }

  void _resetMockState() {
    _applyDataSource(_dataSource, force: true);
  }

  Widget _buildHome(
    BuildContext context,
    BusinessConsoleSection section, {
    InvoiceCenterTab invoiceInitialTab = InvoiceCenterTab.records,
  }) {
    return ValueListenableBuilder<(ThemeMode, Color)>(
      valueListenable: _appearance,
      builder: (context, appearance, _) {
        final (themeMode, accent) = appearance;
        return HomePage(
          section: section,
          onSectionSelected: (nextSection) {
            context.go(_sectionLocation(nextSection));
          },
          onOpenApp: (ConsoleAppEntry app) {
            context.go('/business/apps/${app.id}');
          },
          onManageTeam: (TeamItem team) {
            context.go('/business/team-manage/projects/${team.id}');
          },
          consoleStore: _consoleStore,
          themeMode: themeMode,
          onThemeModeChanged: _setThemeMode,
          accent: accent,
          onAccentChanged: _setAccent,
          invoiceInitialTab: invoiceInitialTab,
        );
      },
    );
  }

  void _setThemeMode(ThemeMode mode) {
    setState(() => _themeMode = mode);
    _appearance.value = (mode, _accent);
  }

  void _setAccent(Color accent) {
    setState(() => _accent = accent);
    _appearance.value = (_themeMode, accent);
  }

  @override
  Widget build(BuildContext context) {
    return RuoQiDataSourceScope(
      selection: _dataSource,
      domains: businessDataSourceDomains,
      showSwitcher: _showDataSourceSwitcher,
      onChanged: _applyDataSource,
      onResetMock: _resetMockState,
      child: RuoQiPlatformScope(
        platform: RuoQiPlatform.pc,
        child: MaterialApp.router(
          key: ValueKey('business-app-$_routerGeneration'),
          title: 'RuoQi B',
          debugShowCheckedModeBanner: false,
          builder: ruoQiSelectionBuilder,
          theme: ruoQiTheme(accent: _accent),
          darkTheme: ruoQiTheme(brightness: Brightness.dark, accent: _accent),
          themeMode: _themeMode,
          routerConfig: _router,
        ),
      ),
    );
  }
}

String _sectionLocation(BusinessConsoleSection section) {
  if (section == BusinessConsoleSection.participation) {
    return '/business/workbench';
  }
  if (section == BusinessConsoleSection.team) {
    return '/business/team';
  }
  return '/business/${_sectionSegment(section)}';
}

String _sectionSegment(BusinessConsoleSection section) {
  return section.routeId;
}

void _leaveRoute(BuildContext context, {required String fallback}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
