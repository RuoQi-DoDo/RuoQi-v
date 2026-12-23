import 'dart:async';
import 'dart:math' as math;

import 'package:common/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../bootstrap/data_source.dart';
import '../common/common.dart';
import '../launcher/miniapp_launcher_item.dart';
import 'hr_controller.dart';
import 'hr_repository.dart';
import 'hr_routes.dart';
import 'hr_style.dart';
import 'pages/home_pages.dart';
import 'pages/profile_pages.dart';
import 'pages/punch_pages.dart';
import 'pages/request_pages.dart';
import 'pages/service_pages.dart';
import 'pages/team_pages.dart';
import 'pages/time_pages.dart';

/// RuoQi 人事小程序。
///
/// 默认使用静态模拟数据。页面和 [HrApi] 之间的边界由 [HrRepository]
/// 隔开，传入真实 repository 即可接入 Horilla。
class HrMiniProgram extends StatefulWidget {
  const HrMiniProgram({
    super.key,
    this.onExit,
    this.repository,
    this.remoteRepository,
    this.useMockData,
  });

  final VoidCallback? onExit;
  final HrRepository? repository;
  final HrRepository? remoteRepository;
  final bool? useMockData;

  static Route<void> route({VoidCallback? onExit}) {
    return MaterialPageRoute<void>(
      builder: (context) =>
          HrMiniProgram(onExit: onExit ?? () => Navigator.of(context).pop()),
    );
  }

  @override
  State<HrMiniProgram> createState() => _HrMiniProgramState();
}

class _HrMiniProgramState extends State<HrMiniProgram> {
  HrAppController? _controller;
  RuoQiDataSourceMode? _boundMode;
  bool _missingProductionConfig = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final scope = RuoQiDataSourceScope.maybeOf(context);
    final mode =
        scope?.selection.modeFor(AppMiniProgramDataDomain.hr.id) ??
        (HrConfig.useMockData
            ? RuoQiDataSourceMode.mock
            : RuoQiDataSourceMode.apiTest);
    final useMockData = widget.useMockData ?? mode.isMock;
    final missingProductionConfig =
        !useMockData &&
        mode == RuoQiDataSourceMode.apiProduction &&
        widget.repository == null &&
        widget.remoteRepository == null &&
        !HrConfig.hasProductionBaseUrl;
    if (_controller != null &&
        _boundMode == mode &&
        _missingProductionConfig == missingProductionConfig) {
      return;
    }
    _controller?.dispose();
    _boundMode = mode;
    _missingProductionConfig = missingProductionConfig;
    if (missingProductionConfig) {
      _controller = null;
      return;
    }
    _controller = HrAppController(
      repository:
          widget.repository ??
          (useMockData
              ? const HrMockRepository()
              : widget.remoteRepository ??
                    HrConfig.repository(
                      mock: false,
                      apiBaseUrl: HrConfig.apiBaseUrlFor(mode),
                    )),
      useMockData: useMockData,
    );
    if (!useMockData) {
      unawaited(_controller!.refresh().catchError((Object _) {}));
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _exit() {
    final callback = widget.onExit;
    if (callback != null) {
      callback();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _showMore() {
    final controller = _controller;
    if (controller == null) return;
    showMiniProgramActionsSheet(
      context,
      title: 'RuoQi 人事',
      subtitle: controller.useMockData ? '员工自助 · 静态数据预览' : '员工自助 · Horilla API',
      icon: Icons.badge_outlined,
      onRestart: controller.resetToHome,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_missingProductionConfig) {
      return _HrProductionConfigMissing(onExit: _exit);
    }
    final controller = _controller;
    if (controller == null) return const SizedBox.shrink();
    return Theme(
      data: HrTheme.data(brightness: Theme.of(context).brightness),
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          final route = controller.route;
          final page = HrPageRouter.build(route, controller);
          final transparentStatusBar = route == HrRoute.me;
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (didPop, result) {
              if (didPop) {
                return;
              }
              if (controller.canGoBack) {
                controller.back();
              } else {
                _exit();
              }
            },
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: transparentStatusBar
                    ? Colors.transparent
                    : HrColors.resolve(context, HrColors.surface),
                statusBarIconBrightness:
                    Theme.of(context).brightness == Brightness.dark
                    ? Brightness.light
                    : Brightness.dark,
                statusBarBrightness:
                    Theme.of(context).brightness == Brightness.dark
                    ? Brightness.dark
                    : Brightness.light,
              ),
              child: Scaffold(
                backgroundColor: Colors.black,
                body: Material(
                  color: HrColors.resolve(context, HrColors.bg),
                  child: Column(
                    children: [
                      if (!transparentStatusBar)
                        MiniProgramStatusBar(
                          backgroundColor: HrColors.resolve(
                            context,
                            HrColors.surface,
                          ),
                          foregroundColor: HrColors.resolve(
                            context,
                            HrColors.ink,
                          ),
                          fallbackHeight: 26,
                          fontSize: 11,
                          iconSize: 13,
                          iconGap: 4,
                        ),
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ColoredBox(
                              color: HrColors.resolve(context, HrColors.bg),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 210),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                layoutBuilder:
                                    (currentChild, previousChildren) {
                                      return Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ...previousChildren,
                                          ?currentChild,
                                        ],
                                      );
                                    },
                                transitionBuilder: (child, animation) {
                                  final begin = Offset(
                                    controller.forward ? 0.07 : -0.07,
                                    0,
                                  );
                                  return SlideTransition(
                                    position: Tween<Offset>(
                                      begin: begin,
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                  );
                                },
                                child: KeyedSubtree(
                                  key: ValueKey(controller.route),
                                  child: controller.route == HrRoute.home
                                      ? page
                                      : MiniProgramPageCanvas(
                                          title: controller.route.title,
                                          showTitle:
                                              !controller.route.isTabRoot,
                                          onBack:
                                              !controller.route.isTabRoot &&
                                                  controller.canGoBack
                                              ? controller.back
                                              : null,
                                          foregroundColor: HrColors.resolve(
                                            context,
                                            HrColors.ink,
                                          ),
                                          child: page,
                                        ),
                                ),
                              ),
                            ),
                            Positioned(
                              top:
                                  (transparentStatusBar
                                      ? MediaQuery.paddingOf(context).top
                                      : 0) +
                                  5,
                              right: 10,
                              child: MiniProgramCapsuleOverlay(
                                miniProgramId: MiniProgramLauncherIds.hr,
                                onMore: _showMore,
                                onClose: _exit,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (controller.route.showsBottomNavigation)
                        _HrBottomNavigation(
                          index: controller.tabIndex,
                          onChanged: controller.switchTab,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _HrProductionConfigMissing extends StatelessWidget {
  const _HrProductionConfigMissing({required this.onExit});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      key: const Key('hr-production-config-missing'),
      appBar: AppBar(
        leading: IconButton(
          tooltip: '返回',
          onPressed: onExit,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('人事 · 生产环境'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  size: 48,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(height: 16),
                Text('生产环境尚未配置', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  '请通过 --dart-define 配置 HR_PRODUCTION_API_BASE_URL。',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(onPressed: onExit, child: const Text('返回')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HrPageRouter {
  const HrPageRouter._();

  static Widget build(HrRoute route, HrAppController controller) {
    return switch (route) {
      HrRoute.signIn => HrSignInPage(controller: controller),
      HrRoute.punch => HrPunchPage(controller: controller),
      HrRoute.faceCheck => HrFaceCheckPage(controller: controller),
      HrRoute.home => HrHomePage(controller: controller),
      HrRoute.attendance => HrAttendancePage(controller: controller),
      HrRoute.leave => HrLeavePage(controller: controller),
      HrRoute.leaveApply => HrLeaveApplyPage(controller: controller),
      HrRoute.leaveAllocation => HrLeaveAllocationPage(controller: controller),
      HrRoute.correction => HrCorrectionPage(controller: controller),
      HrRoute.requests => HrRequestsPage(controller: controller),
      HrRoute.requestCompose => HrRequestComposePage(controller: controller),
      HrRoute.requestShift => HrRequestComposePage(controller: controller),
      HrRoute.requestWorkType => HrRequestComposePage(controller: controller),
      HrRoute.requestAsset => HrRequestComposePage(controller: controller),
      HrRoute.requestReimburse => HrRequestComposePage(controller: controller),
      HrRoute.helpdesk => HrHelpdeskPage(controller: controller),
      HrRoute.payslips => HrPayslipsPage(controller: controller),
      HrRoute.payslipDetail => HrPayslipDetailPage(controller: controller),
      HrRoute.approvals => HrApprovalsPage(controller: controller),
      HrRoute.team => HrTeamPage(controller: controller),
      HrRoute.directory => HrDirectoryPage(controller: controller),
      HrRoute.announcements => HrAnnouncementsPage(controller: controller),
      HrRoute.announcementDetail => HrAnnouncementDetailPage(
        controller: controller,
      ),
      HrRoute.notifications => HrNotificationsPage(controller: controller),
      HrRoute.me => HrMePage(controller: controller),
      HrRoute.personalInfo => HrPersonalInfoPage(controller: controller),
      HrRoute.faceEnrolment => HrFaceEnrolmentPage(controller: controller),
      HrRoute.settings => HrSettingsPage(controller: controller),
    };
  }
}

class _HrBottomNavigation extends StatelessWidget {
  const _HrBottomNavigation({required this.index, required this.onChanged});

  final int index;
  final ValueChanged<int> onChanged;

  static const _items = <(String, IconData)>[
    ('首页', Icons.home_outlined),
    ('时间', Icons.schedule_rounded),
    ('申请', Icons.inbox_outlined),
    ('团队', Icons.groups_2_outlined),
    ('我的', Icons.person_outline_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return ColoredBox(
      color: HrColors.resolve(context, HrColors.bg),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 7, 12, math.max(8, bottom)),
        child: Container(
          height: 58,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: HrColors.ink,
            borderRadius: BorderRadius.circular(23),
            boxShadow: HrShadows.hero,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 3.0;
              const activeFlex = 1.85;
              final unit =
                  (constraints.maxWidth - gap * (_items.length - 1)) /
                  (_items.length - 1 + activeFlex);
              return Row(
                children: [
                  for (var i = 0; i < _items.length; i++) ...[
                    if (i > 0) const SizedBox(width: gap),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 240),
                      curve: Curves.easeOutCubic,
                      width: i == index ? unit * activeFlex : unit,
                      child: Semantics(
                        button: true,
                        selected: i == index,
                        label: localizeMiniProgramLabel(context, _items[i].$1),
                        child: InkWell(
                          key: Key('hr-tab-${_items[i].$1}'),
                          onTap: () => onChanged(i),
                          borderRadius: BorderRadius.circular(18),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 240),
                            decoration: BoxDecoration(
                              color: i == index
                                  ? HrColors.brand
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _items[i].$2,
                                  size: 19,
                                  color: i == index
                                      ? Colors.white
                                      : HrColors.resolve(
                                          context,
                                          HrColors.ink4,
                                        ),
                                ),
                                if (i == index) ...[
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      localizeMiniProgramLabel(
                                        context,
                                        _items[i].$1,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: HrColors.surface,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
