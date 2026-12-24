import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'system/system_settings_dialog.dart';
import 'appearance.dart';
import 'bootstrap/data_source.dart';
import 'console/review/review_store.dart';
import 'console/shell/application_groups.dart';
import 'console/shell/platform_sidebar.dart';
import 'home_page.dart';
import 'tenant/operations_console_dialog.dart';
import 'tenant/operations_store.dart';
import 'wms/wms_console_dialog.dart';

void main() {
  runApp(const PlatformApp());
}

class PlatformApp extends StatefulWidget {
  const PlatformApp({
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
  State<PlatformApp> createState() => _PlatformAppState();
}

class _PlatformAppState extends State<PlatformApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Color _accent = defaultAccentColor;
  late final ValueNotifier<(ThemeMode, Color)> _appearance;
  late GoRouter _router;
  late RuoQiDataSourceSelection _dataSource;
  late final QualificationStore _qualificationStore;
  late final PlatformReviewStore _reviewStore;
  late final OperationsStore _operationsStore;
  final _retiredRouters = <GoRouter>[];
  var _routerGeneration = 0;

  @override
  void initState() {
    super.initState();
    _appearance = ValueNotifier((_themeMode, _accent));
    _dataSource =
        widget.initialDataSource ?? platformDataSourceFromEnvironment();
    _qualificationStore = QualificationStore();
    _reviewStore = PlatformReviewStore(qualificationStore: _qualificationStore);
    _operationsStore = OperationsStore(qualificationStore: _qualificationStore);
    _router = _createRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    for (final router in _retiredRouters) {
      router.dispose();
    }
    _appearance.dispose();
    _reviewStore.dispose();
    _operationsStore.dispose();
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
          initialLocation ?? widget.initialLocation ?? '/platform/workbench',
      redirect: (_, state) =>
          state.uri.path == '/' ? '/platform/workbench' : null,
      routes: [
        GoRoute(
          path: '/platform',
          redirect: (_, state) =>
              state.uri.path == '/platform' ? '/platform/workbench' : null,
          routes: [
            GoRoute(
              path: 'workbench',
              builder: (context, _) =>
                  _buildHome(context, PlatformConsoleSection.workbench),
            ),
            for (final section in PlatformConsoleSection.values)
              if (section != PlatformConsoleSection.workbench)
                GoRoute(
                  path: _sectionSegment(section),
                  builder: (context, _) => _buildHome(context, section),
                ),
            GoRoute(
              path: '$systemConsoleRouteId/:sectionId/:pageRouteId',
              redirect: (_, state) {
                final currentLocation = state.uri.path;
                final canonicalLocation = systemSettingsLocation(
                  state.pathParameters['sectionId'] ?? '',
                  state.pathParameters['pageRouteId'] ?? '',
                );
                return currentLocation == canonicalLocation
                    ? null
                    : canonicalLocation;
              },
              builder: (context, state) {
                return SystemSettingsRoutePage(
                  sectionSlug: state.pathParameters['sectionId'] ?? 'settings',
                  pageRouteId:
                      state.pathParameters['pageRouteId'] ??
                      systemSettingsDefaultPageRouteId,
                  appLabels: platformConsoleLabels,
                  selectedAppIndex: PlatformConsoleDestination.system.index,
                  onAppSelected: (index) {
                    context.go(
                      _consoleLocation(
                        PlatformConsoleDestination.values[index],
                      ),
                    );
                  },
                  onSelectionChanged: (section, pageRouteId) {
                    context.go(systemSettingsLocation(section, pageRouteId));
                  },
                  onExit: () =>
                      _leaveRoute(context, fallback: '/platform/workbench'),
                );
              },
            ),
            GoRoute(
              path: '$tenantConsoleRouteId/:itemId',
              builder: (context, state) {
                return OperationsConsoleRoutePage(
                  selectedId: state.pathParameters['itemId'] ?? 'tenant-list',
                  appLabels: platformConsoleLabels,
                  selectedAppIndex: PlatformConsoleDestination.operations.index,
                  onAppSelected: (index) {
                    context.go(
                      _consoleLocation(
                        PlatformConsoleDestination.values[index],
                      ),
                    );
                  },
                  onItemSelected: (itemId) {
                    context.go('/platform/tenant/$itemId');
                  },
                  reviewStore: _reviewStore,
                  operationsStore: _operationsStore,
                  onExit: () =>
                      _leaveRoute(context, fallback: '/platform/workbench'),
                );
              },
            ),
            GoRoute(
              path: '$wmsConsoleRouteId/:sectionId',
              builder: (context, state) {
                return WmsConsoleRoutePage(
                  sectionId: state.pathParameters['sectionId'] ?? 'rules',
                  appLabels: platformConsoleLabels,
                  selectedAppIndex: PlatformConsoleDestination.wms.index,
                  onAppSelected: (index) {
                    context.go(
                      _consoleLocation(
                        PlatformConsoleDestination.values[index],
                      ),
                    );
                  },
                  onSectionSelected: (sectionId) {
                    context.go('/platform/wms/$sectionId');
                  },
                  onExit: () =>
                      _leaveRoute(context, fallback: '/platform/workbench'),
                );
              },
            ),
          ],
        ),
      ],
      errorBuilder: (context, _) =>
          _buildHome(context, PlatformConsoleSection.workbench),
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

  Widget _buildHome(BuildContext context, PlatformConsoleSection section) {
    return ValueListenableBuilder<(ThemeMode, Color)>(
      valueListenable: _appearance,
      builder: (context, appearance, _) {
        final (themeMode, accent) = appearance;
        return HomePage(
          initialSection: section,
          onSectionSelected: (nextSection) {
            context.go(_sectionLocation(nextSection));
          },
          onConsoleSelected: (destination) {
            context.go(_consoleLocation(destination));
          },
          themeMode: themeMode,
          onThemeModeChanged: _setThemeMode,
          accent: accent,
          onAccentChanged: _setAccent,
          reviewStore: _reviewStore,
          operationsStore: _operationsStore,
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
      domains: platformDataSourceDomains,
      showSwitcher: _showDataSourceSwitcher,
      onChanged: _applyDataSource,
      onResetMock: _resetMockState,
      child: RuoQiPlatformScope(
        platform: RuoQiPlatform.pc,
        child: MaterialApp.router(
          key: ValueKey('platform-app-$_routerGeneration'),
          title: 'RuoQi P',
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

String _sectionLocation(PlatformConsoleSection section) {
  if (section == PlatformConsoleSection.workbench) {
    return '/platform/workbench';
  }
  return '/platform/${_sectionSegment(section)}';
}

String _sectionSegment(PlatformConsoleSection section) {
  return section.routeId;
}

String _consoleLocation(PlatformConsoleDestination destination) {
  return switch (destination) {
    PlatformConsoleDestination.system => systemSettingsLocation(
      'settings',
      systemSettingsDefaultPageRouteId,
    ),
    PlatformConsoleDestination.operations => '/platform/tenant/tenant-list',
    PlatformConsoleDestination.wms => '/platform/wms/rules',
  };
}

void _leaveRoute(BuildContext context, {required String fallback}) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(fallback);
  }
}
