import 'dart:async';

import 'package:common/common.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'appearance.dart';
import 'bootstrap/data_source.dart';
import 'localization.dart';
import 'miniapp/common/miniapp_pin.dart';
import 'miniapp/launcher/miniapp_library_controller.dart';
import 'pages/account/account.dart';

/// Web 打包时启用全站文案选择，移动端 App 保持原生手势行为。
TransitionBuilder? platformSelectionBuilder({bool isWeb = kIsWeb}) {
  return isWeb ? ruoQiSelectionBuilder : null;
}

/// 业务应用共享外壳，不依赖业务组注册表。
class BusinessAppFrame extends StatefulWidget {
  const BusinessAppFrame({
    super.key,
    required this.title,
    required this.home,
    this.miniProgramPinController,
    this.themeController,
    this.initialDataSource,
    this.enableDataSourceSwitcher,
  });

  final String title;
  final WidgetBuilder home;
  final MiniProgramPinController? miniProgramPinController;
  final BusinessThemeController? themeController;
  final RuoQiDataSourceSelection? initialDataSource;
  final bool? enableDataSourceSwitcher;

  @override
  State<BusinessAppFrame> createState() => _BusinessAppFrameState();
}

class _BusinessAppFrameState extends State<BusinessAppFrame> {
  late final BusinessThemeController _themeController;
  BusinessThemeController? _ownedThemeController;
  final AccountController _accountController = AccountController();
  final MiniProgramLibraryController _miniProgramLibrary =
      MiniProgramLibraryController();
  MiniProgramPinController? _ownedMiniProgramPinController;
  late final MiniProgramPinController _miniProgramPinController;
  late RuoQiDataSourceSelection _dataSource;
  var _resetGeneration = 0;

  @override
  void initState() {
    super.initState();
    _themeController =
        widget.themeController ??
        (_ownedThemeController = BusinessThemeController());
    _miniProgramPinController =
        widget.miniProgramPinController ??
        (_ownedMiniProgramPinController = MiniProgramPinController());
    _dataSource =
        widget.initialDataSource ?? appMiniProgramDataSourceFromEnvironment();
    unawaited(_miniProgramPinController.initialize());
  }

  @override
  void dispose() {
    _ownedThemeController?.dispose();
    _accountController.dispose();
    _miniProgramLibrary.dispose();
    _ownedMiniProgramPinController?.dispose();
    super.dispose();
  }

  bool get _showDataSourceSwitcher {
    return RuoQiDataSourceEnvironment.switchEnabled &&
        (widget.enableDataSourceSwitcher ?? true);
  }

  void _applyDataSource(RuoQiDataSourceSelection next) {
    final normalized = normalizeAppMiniProgramDataSource(next);
    if (normalized == _dataSource) return;
    setState(() => _dataSource = normalized);
  }

  void _resetPrototypeState() {
    setState(() => _resetGeneration++);
  }

  @override
  Widget build(BuildContext context) {
    return RuoQiDataSourceScope(
      selection: _dataSource,
      domains: appMiniProgramDataSourceDomains,
      showSwitcher: _showDataSourceSwitcher,
      onChanged: _applyDataSource,
      onResetMock: _resetPrototypeState,
      child: MiniProgramPinScope(
        controller: _miniProgramPinController,
        child: MiniProgramLibraryScope(
          controller: _miniProgramLibrary,
          child: BusinessThemeScope(
            controller: _themeController,
            child: AccountScope(
              controller: _accountController,
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  _themeController,
                  _miniProgramPinController,
                ]),
                builder: (context, child) {
                  return RuoQiPlatformScope(
                    platform: RuoQiPlatform.mobile,
                    child: MaterialApp(
                      key: ValueKey('mini-app-material-$_resetGeneration'),
                      title: widget.title,
                      debugShowCheckedModeBanner: false,
                      builder: (context, child) {
                        final media = MediaQuery.of(context);
                        Widget content = MediaQuery(
                          data: media.copyWith(
                            textScaler: _PreferenceTextScaler(
                              media.textScaler,
                              _themeController.fontScale,
                            ),
                          ),
                          child: child!,
                        );
                        final selectionBuilder = platformSelectionBuilder();
                        if (selectionBuilder != null) {
                          content = selectionBuilder(context, content);
                        }
                        return content;
                      },
                      locale: _themeController.locale,
                      localeResolutionCallback: resolveAppLocale,
                      supportedLocales: AppLocalizations.supportedLocales,
                      localizationsDelegates: const [
                        AppLocalizations.delegate,
                        ...GlobalMaterialLocalizations.delegates,
                      ],
                      theme: miniAppTheme(accent: defaultAccentColor),
                      darkTheme: miniAppTheme(
                        brightness: Brightness.dark,
                        accent: defaultAccentColor,
                      ),
                      themeMode: _themeController.mode,
                      home: Builder(builder: widget.home),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PreferenceTextScaler extends TextScaler {
  const _PreferenceTextScaler(this.system, this.factor);

  final TextScaler system;
  final double factor;

  @override
  double scale(double fontSize) => system.scale(fontSize) * factor;

  @override
  double get textScaleFactor => scale(14) / 14;

  @override
  bool operator ==(Object other) =>
      other is _PreferenceTextScaler &&
      other.system == system &&
      other.factor == factor;

  @override
  int get hashCode => Object.hash(system, factor);
}

void runBusinessApp({required String title, required WidgetBuilder home}) {
  runApp(BusinessAppFrame(title: title, home: home));
}
