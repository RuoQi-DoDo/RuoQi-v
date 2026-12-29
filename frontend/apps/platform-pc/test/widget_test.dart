import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/console/shell/platform_sidebar.dart';
import 'package:ruoqi_platform_pc/main.dart';

/// 当前应用主题模式（顶栏背景模式切换的结果）。
ThemeMode? _themeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

String _currentLocation(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  final router = app.routerConfig! as GoRouter;
  return router.routerDelegate.currentConfiguration.uri.toString();
}

void main() {
  testWidgets('Platform home shows IDM operator pages', (tester) async {
    await tester.pumpWidget(const PlatformApp());

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      'RuoQi P',
    );
    expect(find.text('RuoQi-Platform'), findsOneWidget);
    expect(find.text('系统管理'), findsOneWidget);
    expect(find.text('系统全局管理'), findsOneWidget);
    expect(find.text('商业运营'), findsOneWidget);
    expect(find.text('客户、订阅与准入管理'), findsOneWidget);
    expect(find.text('租户域'), findsOneWidget);
    expect(find.text('管理后台'), findsNothing);
    expect(find.text('一账通 ID'), findsNothing);
    expect(find.text('运营端'), findsNothing);
    expect(find.text('SSO'), findsNothing);
    expect(find.text('WMS管理'), findsOneWidget);
    expect(find.text('仓库管理后台'), findsOneWidget);
    expect(find.text('WMS'), findsNothing);
    expect(find.text('规则引擎'), findsNothing);
    expect(find.text('platform-pc · v1.0.0'), findsNothing);
    for (final label in [
      '工作台',
      '任务',
      '动态',
      '团队',
      '本土化',
      '密钥',
      '多因素',
      '安全',
      '主题',
      '个人档案',
    ]) {
      expect(find.text(label), findsWidgets, reason: '左侧导航应有 $label');
    }
    for (final group in ['业务', '账号', '个人']) {
      expect(
        find.descendant(
          of: find.byType(PlatformSidebar),
          matching: find.text(group),
        ),
        findsOneWidget,
        reason: '平台侧栏应有 $group 分组',
      );
    }
    final groupLabel = tester.widget<Text>(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('账号'),
      ),
    );
    expect(groupLabel.style?.fontSize, 11);
    expect(groupLabel.style?.fontWeight, FontWeight.w500);
    final groupContext = tester.element(find.text('账号'));
    expect(
      groupLabel.style?.color,
      Theme.of(groupContext).extension<RuQiThemeExtension>()?.inkMuted ??
          Theme.of(groupContext).colorScheme.onSurfaceVariant,
    );
    Finder inPlatformSidebar(String label) => find.descendant(
      of: find.byType(PlatformSidebar),
      matching: find.text(label),
    );
    expect(
      tester.getTopLeft(inPlatformSidebar('工作台')).dy,
      lessThan(tester.getTopLeft(inPlatformSidebar('业务')).dy),
      reason: '工作台应位于业务分组上方',
    );
    expect(
      tester.getTopLeft(inPlatformSidebar('本土化')).dy,
      greaterThan(tester.getTopLeft(inPlatformSidebar('安全')).dy),
      reason: '本土化应位于账号分组之后',
    );
    expect(
      tester.getTopLeft(inPlatformSidebar('本土化')).dy,
      lessThan(tester.getTopLeft(inPlatformSidebar('主题')).dy),
      reason: '本土化应放入个人分组',
    );
    expect(find.text('3'), findsOneWidget);
    expect(find.text('系统后台'), findsNothing);
    expect(find.text('客户后台'), findsNothing);
    expect(find.text('WMS 后台'), findsNothing);
    expect(find.text('资质档案'), findsNothing);

    // 整页文案可选中复制：页头、卡片、页脚都在 SelectionArea 内。
    expect(
      find.ancestor(
        of: find.text('平台工作台'),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );

    // 品牌图标与文字在左，背景模式切换和账号菜单依次靠右。
    expect(find.byType(RuQiBrandMark), findsOneWidget);
    final logo = tester.getCenter(find.byType(RuQiBrandMark));
    final brand = tester.getCenter(find.text('RuoQi-Platform'));
    final switchCenter = tester.getCenter(find.byType(RuQiThemeModeSwitch));
    expect(logo.dx, lessThan(brand.dx));
    expect(switchCenter.dx, greaterThan(brand.dx));
    expect(
      tester.getRect(find.byTooltip('账号菜单')).left,
      greaterThan(switchCenter.dx),
      reason: '账号菜单应在背景模式切换右侧',
    );
  });

  testWidgets('顶栏账号菜单：头像在开关右侧，面板贴头像下方', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    final avatar = tester.getRect(find.byTooltip('账号菜单'));
    expect(avatar.top, lessThan(56), reason: '头像应落在顶栏内');

    await tester.tap(find.byTooltip('账号菜单'));
    await tester.pumpAndSettle();

    // 面板内容：姓名 + 邮箱 + 退出菜单项。
    expect(find.text('Jengro'), findsOneWidget);
    expect(find.text('avey777@outlook.com'), findsOneWidget);
    expect(find.text('退出'), findsOneWidget);
    expect(find.byKey(const ValueKey('user-menu-shortcut-L')), findsOneWidget);

    // 面板在头像正下方，右边缘与头像对齐。
    final nameRect = tester.getRect(find.text('Jengro'));
    expect(nameRect.top, greaterThanOrEqualTo(avatar.bottom));
    expect(nameRect.right, lessThanOrEqualTo(avatar.right + 1));

    // 点击面板外关闭。
    await tester.tapAt(const Offset(100, 20));
    await tester.pumpAndSettle();
    expect(find.text('Jengro'), findsNothing);
  });

  testWidgets('platform console 左侧导航切换账户页面', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('任务'));
    await tester.pumpAndSettle();
    expect(find.text('创建任务'), findsOneWidget);

    await tester.tap(find.text('团队'));
    await tester.pumpAndSettle();
    expect(find.text('新建团队'), findsOneWidget);

    await tester.tap(find.text('个人档案'));
    await tester.pumpAndSettle();
    expect(find.text('更换头像'), findsOneWidget);
  });

  testWidgets('侧栏悬停只加深图标文字，选中项保持主色容器', (tester) async {
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    Color? backgroundOf(String section) {
      final item = find.byKey(ValueKey('platform-nav-$section'));
      final container = tester.widget<AnimatedContainer>(
        find
            .descendant(of: item, matching: find.byType(AnimatedContainer))
            .first,
      );
      return (container.decoration as BoxDecoration?)?.color;
    }

    final theme = Theme.of(tester.element(find.text('RuoQi-Platform')));
    expect(backgroundOf('tasks'), Colors.transparent);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(
      location: tester.getCenter(
        find.byKey(const ValueKey('platform-nav-tasks')),
      ),
    );
    await tester.pumpAndSettle();
    expect(backgroundOf('tasks'), Colors.transparent);
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('platform-nav-tasks')),
              matching: find.text('任务'),
            ),
          )
          .style
          ?.color,
      theme.colorScheme.onSurface,
    );
    expect(
      tester
          .widget<InkWell>(
            find
                .descendant(
                  of: find.byKey(const ValueKey('platform-nav-tasks')),
                  matching: find.byType(InkWell),
                )
                .first,
          )
          .hoverColor,
      Colors.transparent,
    );

    await gesture.moveTo(
      tester.getCenter(find.byKey(const ValueKey('platform-nav-workbench'))),
    );
    await tester.pumpAndSettle();
    expect(backgroundOf('workbench'), theme.colorScheme.primaryContainer);
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('platform-nav-workbench')),
              matching: find.text('工作台'),
            ),
          )
          .style
          ?.color,
      theme.colorScheme.primary,
    );
    await gesture.removePointer();
  });

  testWidgets('控制台主题页切换强调色并应用到整个平台', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('主题'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('背景模式'), findsOneWidget);
    expect(find.text('强调色'), findsOneWidget);
    expect(find.text('当前：紫色'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('强调色'))).colorScheme.primary,
      const Color(0xFF9333EA),
    );

    await tester.tap(find.byKey(const ValueKey('theme-accent-青色')));
    await tester.pumpAndSettle();

    expect(find.text('当前：青色'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('强调色'))).colorScheme.primary,
      const Color(0xFF0D9488),
    );

    await tester.tap(find.byKey(const ValueKey('theme-mode-dark')));
    await tester.pumpAndSettle();
    expect(_themeMode(tester), ThemeMode.dark);

    await tester.tap(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('个人档案'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(PlatformSidebar),
        matching: find.text('主题'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('当前：暗色'), findsOneWidget);
    expect(find.text('当前：青色'), findsOneWidget);
  });

  testWidgets('账号菜单「退出」经二次确认后给出退出反馈', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('账号菜单'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('退出'));
    await tester.pumpAndSettle();

    expect(find.text('退出登录'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '退出'));
    await tester.pumpAndSettle();

    expect(find.text('已退出登录（原型）'), findsOneWidget);
  });

  testWidgets('账号菜单角标 L 对应退出快捷键', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.keyL);
    await tester.pumpAndSettle();
    expect(find.text('退出登录'), findsOneWidget);
  });

  testWidgets('顶栏背景模式切换：跟随系统 / 亮色 / 暗色三档', (tester) async {
    await tester.pumpWidget(const PlatformApp());

    // 顶栏背景模式三档。
    for (final label in ['跟随系统', '亮色', '暗色']) {
      expect(find.byTooltip(label), findsOneWidget, reason: '顶栏应有 $label');
    }
    expect(_themeMode(tester), ThemeMode.light);

    await tester.tap(find.byTooltip('暗色'));
    await tester.pumpAndSettle();
    expect(_themeMode(tester), ThemeMode.dark);

    await tester.tap(find.byTooltip('跟随系统'));
    await tester.pumpAndSettle();
    expect(_themeMode(tester), ThemeMode.system);

    await tester.tap(find.byTooltip('亮色'));
    await tester.pumpAndSettle();
    expect(_themeMode(tester), ThemeMode.light);
  });

  testWidgets('暗色顶栏的品牌文案仍取 onSurface（不退化成黑色）', (tester) async {
    await tester.pumpWidget(const PlatformApp());
    await tester.tap(find.byTooltip('暗色'));
    await tester.pumpAndSettle();

    final titleContext = tester.element(find.text('RuoQi-Platform'));
    // SelectionArea 会给文本套一层 MouseRegion，需下探到 RichText 才能取到段落样式。
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.text('RuoQi-Platform'),
        matching: find.byType(RichText),
      ),
    );
    expect(
      (paragraph.text as TextSpan).style?.color,
      Theme.of(titleContext).colorScheme.onSurface,
    );
  });

  testWidgets('入口卡片仍可点击打开弹窗（SelectionArea 不吞点击）', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('商业运营'));
    await tester.pumpAndSettle();
    expect(find.text('商业运营'), findsOneWidget);
    expect(find.byTooltip('返回工作台'), findsOneWidget);
    expect(_currentLocation(tester), '/platform/tenant/tenant-list');

    tester.view.reset();
  });

  testWidgets('平台控制台应用菜单可切换后台', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PlatformApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('系统管理'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('切换应用'), findsOneWidget);
    expect(find.text('RuoQi-Platform'), findsOneWidget);
    expect(find.text('RuoQi'), findsNothing);
    expect(_currentLocation(tester), '/platform/system/settings/general');

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, '系统管理'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, 'WMS管理'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    await tester.tap(find.widgetWithText(MenuItemButton, '商业运营'));
    await tester.pumpAndSettle();
    expect(find.text('商业运营'), findsOneWidget);
    expect(_currentLocation(tester), '/platform/tenant/tenant-list');

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, '系统管理'));
    await tester.pumpAndSettle();
    expect(find.text('管理后台'), findsOneWidget);
    expect(find.byTooltip('切换应用'), findsOneWidget);
  });

  testWidgets('切换应用只更新菜单板块内容而不跳转路由', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/system/menus/menus'),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('application-group-platform')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('application-group-business')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('application-app-platform-workbench')),
    );
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/platform/system/menus/menus');
    expect(find.text('/workbench/tasks'), findsOneWidget);
    expect(find.text('/settings'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('application-app-platform-operations')),
    );
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/platform/system/menus/menus');
    expect(find.text('/tenant/list'), findsOneWidget);
    expect(find.text('/workbench/tasks'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('application-app-business-tos-store')),
    );
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/platform/system/menus/menus');
    expect(find.text('/business/tos-store/products'), findsOneWidget);
    expect(find.text('/tenant/list'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('系统管理页面切换使用可读语义路由', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/system/settings/general'),
    );
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/platform/system/settings/general');

    await tester.tap(find.text('验证消息').hitTestable().first);
    await tester.pumpAndSettle();
    expect(
      _currentLocation(tester),
      '/platform/system/settings/verification-messages',
    );

    await tester.tap(find.text('渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/channels/identity-auth');

    await tester.tap(find.text('时区渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(
      _currentLocation(tester),
      '/platform/system/channels/timezone-channel',
    );

    await tester.tap(find.text('汇率渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(
      _currentLocation(tester),
      '/platform/system/channels/exchange-rate-channel',
    );

    await tester.tap(find.text('AI渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/channels/ai-channel');

    await tester.tap(find.text('其他渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(
      _currentLocation(tester),
      '/platform/system/channels/external-channels',
    );

    await tester.tap(find.text('OTT渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/channels/ott-messages');

    await tester.tap(find.text('支付渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/channels/payment');

    await tester.tap(find.text('用户').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/users/users');

    await tester.tap(find.text('应用域').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/domains/list');

    await tester.tap(find.text('门户与端').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/domains/portals');

    await tester.tap(find.text('应用市场').hitTestable().first);
    await tester.pumpAndSettle();
    expect(_currentLocation(tester), '/platform/system/domains/market');
  });

  testWidgets('旧设置渠道路由重定向到渠道板块', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/system/settings/sms'),
    );
    await tester.pumpAndSettle();

    expect(_currentLocation(tester), '/platform/system/channels/sms');
    expect(find.text('配置短信服务商与发送渠道。'), findsOneWidget);
  });

  testWidgets('根地址重定向到平台工作台', (tester) async {
    await tester.pumpWidget(const PlatformApp(initialLocation: '/'));
    await tester.pumpAndSettle();

    expect(find.text('平台工作台'), findsOneWidget);
    expect(_currentLocation(tester), '/platform/workbench');
    expect(tester.takeException(), isNull);
  });

  testWidgets('深链接可恢复商业运营角色权限页面', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const PlatformApp(initialLocation: '/platform/tenant/role-permissions'),
    );
    await tester.pumpAndSettle();

    expect(find.text('商业运营'), findsOneWidget);
    expect(find.text('角色权限'), findsWidgets);
    expect(find.text('团队所有者'), findsOneWidget);
    expect(_currentLocation(tester), '/platform/tenant/role-permissions');
    expect(tester.takeException(), isNull);
  });
}
