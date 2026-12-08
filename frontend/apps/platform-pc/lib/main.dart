import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'system/system_settings_dialog.dart';
import 'appearance.dart';
import 'console/shell/platform_sidebar.dart';
import 'home_page.dart';
import 'tenant/operations_console_dialog.dart';
import 'wms/wms_console_dialog.dart';

void main() {
  runApp(const PlatformApp());
}

class PlatformApp extends StatefulWidget {
  const PlatformApp({super.key, this.initialLocation});

  /// 供深链接和路由测试指定初始位置。
  final String? initialLocation;

  @override
  State<PlatformApp> createState() => _PlatformAppState();
}

class _PlatformAppState extends State<PlatformApp> {
  ThemeMode _themeMode = ThemeMode.light;
  Color _accent = defaultAccentColor;
  late final ValueNotifier<(ThemeMode, Color)> _appearance;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _appearance = ValueNotifier((_themeMode, _accent));
    _router = _createRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    _appearance.dispose();
    super.dispose();
  }

  GoRouter _createRouter() {
    return GoRouter(
      initialLocation: widget.initialLocation ?? '/platform/workbench',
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
                  appLabels: _consoleLabels,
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
                  appLabels: _consoleLabels,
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
                  appLabels: _consoleLabels,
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
    return RuoQiPlatformScope(
      platform: RuoQiPlatform.pc,
      child: MaterialApp.router(
        title: 'RuoQi P',
        debugShowCheckedModeBanner: false,
        builder: ruoQiSelectionBuilder,
        theme: ruoQiTheme(accent: _accent),
        darkTheme: ruoQiTheme(brightness: Brightness.dark, accent: _accent),
        themeMode: _themeMode,
        routerConfig: _router,
      ),
    );
  }
}

final _consoleLabels = [
  for (final destination in PlatformConsoleDestination.values)
    destination.label,
];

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
