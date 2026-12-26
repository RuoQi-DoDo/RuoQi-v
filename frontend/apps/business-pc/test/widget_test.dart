import 'dart:ui' show PointerDeviceKind;

import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:ruoqi_business_pc/main.dart';

String _currentLocation(WidgetTester tester) {
  final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
  final router = app.routerConfig! as GoRouter;
  return router.routerDelegate.currentConfiguration.uri.toString();
}

void main() {
  testWidgets('工作台作为默认首页并展示已开通订阅', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).title,
      'RuoQi B',
    );
    expect(find.text('RuoQi-Business'), findsOneWidget);
    expect(find.byType(RuQiBrandMark), findsOneWidget);
    expect(find.text('账号管理'), findsNothing);
    expect(
      find.byKey(const ValueKey('business-nav-participation')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('business-nav-profile')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('business-nav-qualification')),
      findsOneWidget,
    );
    expect(
      tester
          .getTopLeft(find.byKey(const ValueKey('business-nav-qualification')))
          .dy,
      lessThan(
        tester
            .getTopLeft(find.byKey(const ValueKey('business-nav-profile')))
            .dy,
      ),
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('business-nav-market'))).dy,
      greaterThan(
        tester
            .getTopLeft(find.byKey(const ValueKey('business-nav-profile')))
            .dy,
      ),
      reason: '应用市场应位于左侧菜单最下面',
    );
    expect(find.text('工作台'), findsWidgets);
    expect(find.text('申请记录'), findsNothing);
    expect(find.text('WMS 货主端'), findsOneWidget);
    expect(find.text('TMS商家'), findsNothing);
    expect(
      tester.getTopLeft(find.text('TOS广告主')).dy,
      lessThan(tester.getTopLeft(find.text('WMS 货主端')).dy),
    );
    expect(find.text('进入'), findsNWidgets(5));
    expect(find.text('所有者'), findsWidgets);
    expect(find.text('成员'), findsWidgets);
    expect(find.text('创建'), findsNothing);
    expect(find.text('business-pc · v1.0.0'), findsNothing);
    for (final title in ['TOS广告主', 'TOS店铺']) {
      expect(find.text(title), findsOneWidget, reason: '应有 $title 入口');
    }
    for (final section in [
      'participation',
      'subscription',
      'tasks',
      'activity',
      'team',
      'billing',
      'recharge',
      'rechargeBilling',
      'receiptBilling',
      'receiptApply',
      'myBalance',
      'balanceLedger',
      'cardWallet',
      'invoiceRecords',
      'localization',
      'keys',
      'mfa',
      'security',
      'market',
      'theme',
      'qualification',
      'profile',
    ]) {
      expect(
        find.byKey(ValueKey('business-nav-$section')),
        findsOneWidget,
        reason: '应有 $section 账户菜单',
      );
    }
    expect(
      find.byKey(const ValueKey('business-nav-invoiceApply')),
      findsNothing,
    );
    for (final group in ['业务', '我的钱包', '外部收支', '发票', '协作', '账号', '个人', '发现']) {
      expect(find.text(group), findsOneWidget, reason: '侧栏应有 $group 分组');
    }
    expect(
      find.byKey(const ValueKey('business-group-财务')),
      findsNothing,
      reason: '我的钱包和外部收支应直接作为一级分组',
    );
    final groupLabel = tester.widget<Text>(find.text('账号'));
    expect(groupLabel.style?.fontSize, 11);
    expect(groupLabel.style?.fontWeight, FontWeight.w500);
    final groupContext = tester.element(find.text('账号'));
    expect(
      groupLabel.style?.color,
      Theme.of(groupContext).extension<RuQiThemeExtension>()?.inkMuted ??
          Theme.of(groupContext).colorScheme.onSurfaceVariant,
    );
    double navTop(String name) =>
        tester.getTopLeft(find.byKey(ValueKey('business-nav-$name'))).dy;
    expect(
      navTop('participation'),
      lessThan(navTop('subscription')),
      reason: '工作台应位于业务分组上方',
    );
    expect(
      navTop('qualification'),
      greaterThan(navTop('billing')),
      reason: '资质管理应位于业务分组内',
    );
    expect(
      navTop('myBalance'),
      lessThan(navTop('balanceLedger')),
      reason: '我的钱包应按我的余额、余额流水排列',
    );
    expect(
      navTop('balanceLedger'),
      lessThan(navTop('recharge')),
      reason: '外部收支应位于我的钱包之后',
    );
    expect(
      navTop('recharge'),
      lessThan(navTop('rechargeBilling')),
      reason: '外部收支应依次展示支付申请、支付账单',
    );
    expect(
      navTop('receiptApply'),
      lessThan(navTop('receiptBilling')),
      reason: '外部收支应依次展示收款申请、收款账单',
    );
    expect(
      navTop('receiptBilling'),
      lessThan(navTop('cardWallet')),
      reason: '卡包管理应位于收款账单下方',
    );
    expect(
      navTop('team'),
      greaterThan(navTop('qualification')),
      reason: '协作分组应位于业务分组之后',
    );
    expect(
      navTop('team'),
      lessThan(navTop('tasks')),
      reason: '协作分组应依次展示团队、任务、动态',
    );
    expect(
      navTop('tasks'),
      lessThan(navTop('activity')),
      reason: '协作分组应依次展示团队、任务、动态',
    );
    expect(
      navTop('activity'),
      lessThan(navTop('keys')),
      reason: '协作分组应位于账号分组之前',
    );
    expect(
      navTop('localization'),
      greaterThan(navTop('security')),
      reason: '本土化应位于账号分组之后',
    );
    expect(
      navTop('localization'),
      lessThan(navTop('theme')),
      reason: '本土化应位于个人分组内',
    );
  });

  testWidgets('左侧账号菜单切换个人档案、资质管理和应用市场', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-profile')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-profile')));
    await tester.pumpAndSettle();
    expect(find.text('个人档案'), findsWidgets);
    expect(find.text('基本信息'), findsOneWidget);
    expect(find.text('业务入口'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('business-nav-qualification')));
    await tester.pumpAndSettle();
    expect(find.text('资质管理'), findsWidgets);
    expect(find.text('企业资质记录'), findsOneWidget);
    expect(find.text('新增资质'), findsOneWidget);
    expect(find.text('Growth Partner Ltd.'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-market')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-market')));
    await tester.pumpAndSettle();
    expect(find.text('应用市场'), findsWidgets);
    expect(find.text('TospinoMall'), findsOneWidget);
    expect(find.text('用户授权'), findsOneWidget);
    expect(find.text('平台审核'), findsNWidgets(3));
    expect(find.text('重新授权'), findsOneWidget);
    expect(find.text('申请订阅'), findsNWidgets(3));
    expect(find.text('管理应用'), findsNothing);
    expect(find.text('添加应用'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('business-nav-participation')));
    await tester.pumpAndSettle();
    expect(find.text('工作台'), findsWidgets);
    expect(find.text('TMS商家'), findsNothing);
    expect(find.text('TOS广告主'), findsOneWidget);
  });

  testWidgets('应用市场申请订阅支持完整四步流程', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-market')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-market')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '申请订阅').first);
    await tester.pumpAndSettle();

    expect(find.byType(Dialog), findsNothing);
    expect(find.text('申请订阅 TosERP'), findsOneWidget);
    expect(find.text('1. 合作身份'), findsOneWidget);
    expect(find.text('2. 企业资料申请'), findsOneWidget);
    expect(find.text('3. 业务联系人'), findsOneWidget);
    expect(find.text('4. 业务准入审核'), findsOneWidget);
    expect(find.text('合作身份'), findsWidgets);
    expect(find.text('TosERP 申请信息'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('market-onboarding-field-0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('market-onboarding-field-1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('market-onboarding-next')));
    await tester.pumpAndSettle();
    expect(find.text('订阅信息'), findsOneWidget);
    expect(find.text('企业资质来源'), findsOneWidget);
    expect(find.text('企业主体'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('market-onboarding-next')));
    await tester.pumpAndSettle();
    expect(find.text('业务联系人'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('market-onboarding-contact-name')),
      'Alex Mensah',
    );
    await tester.enterText(
      find.byKey(const ValueKey('market-onboarding-contact-email')),
      'alex@growthpartner.example',
    );
    await tester.enterText(
      find.byKey(const ValueKey('market-onboarding-contact-phone')),
      '+233 20 123 4567',
    );
    await tester.tap(find.byKey(const ValueKey('market-onboarding-next')));
    await tester.pumpAndSettle();

    expect(find.text('准入审核已提交'), findsOneWidget);
    expect(find.text('业务准入审核中'), findsOneWidget);
    expect(find.text('Alex Mensah'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('market-onboarding-next')));
    await tester.pumpAndSettle();

    expect(find.text('应用市场'), findsWidgets);
    expect(find.text('TosERP 订阅申请已提交'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('business-nav-subscription')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('审核中').first);
    await tester.pumpAndSettle();
    expect(find.text('TosERP · toserp-growth-partner-ltd'), findsOneWidget);
    expect(find.text('订阅审核中'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('订阅流程步骤条可直接点击进入查看', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-market')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-market')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '申请订阅').first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('3. 业务联系人'));
    await tester.pumpAndSettle();
    expect(find.text('业务联系人'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('market-onboarding-contact-name')),
      findsOneWidget,
    );

    await tester.tap(find.text('2. 企业资料申请'));
    await tester.pumpAndSettle();
    expect(find.text('订阅信息'), findsOneWidget);

    await tester.tap(find.text('4. 业务准入审核'));
    await tester.pumpAndSettle();
    expect(find.text('业务准入审核'), findsOneWidget);
    expect(find.text('待提交'), findsOneWidget);
    expect(find.text('提交申请'), findsOneWidget);
    expect(find.text('准入审核已提交'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('资质管理支持新增企业资质并提交审核', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('business-nav-qualification')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '新增资质'));
    await tester.pumpAndSettle();

    expect(find.text('新增资质信息'), findsOneWidget);
    expect(find.text('1. 法人证件'), findsOneWidget);
    expect(find.text('证件信息（法人）'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('qualification-legal-name')),
      'Ama Mensah',
    );
    await tester.enterText(
      find.byKey(const ValueKey('qualification-document-number')),
      'GHA-778899001',
    );
    await tester.tap(find.byKey(const ValueKey('qualification-permanent')));
    await tester.ensureVisible(
      find.byKey(const ValueKey('qualification-handheld-upload')),
    );
    await tester.tap(
      find.byKey(const ValueKey('qualification-handheld-upload')),
    );
    await tester.tap(find.byKey(const ValueKey('qualification-front-upload')));
    await tester.tap(find.byKey(const ValueKey('qualification-back-upload')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('qualification-next')));
    await tester.pumpAndSettle();

    expect(find.text('企业信息'), findsWidgets);
    await tester.enterText(
      find.byKey(const ValueKey('qualification-company-name')),
      'Lagos Partner Ltd.',
    );
    await tester.enterText(
      find.byKey(const ValueKey('qualification-registration-number')),
      'NG-LAG-2026-088',
    );
    await tester.ensureVisible(
      find.byKey(const ValueKey('qualification-license-upload')),
    );
    await tester.tap(
      find.byKey(const ValueKey('qualification-license-upload')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('qualification-next')));
    await tester.pumpAndSettle();

    expect(find.text('提交审核'), findsWidgets);
    await tester.ensureVisible(
      find.byKey(const ValueKey('qualification-confirm')),
    );
    await tester.tap(find.byKey(const ValueKey('qualification-confirm')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('qualification-next')));
    await tester.pumpAndSettle();

    expect(find.text('企业资质已提交审核'), findsOneWidget);
    expect(find.text('Lagos Partner Ltd.'), findsOneWidget);
    expect(find.text('审核中'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('侧栏悬停只加深图标文字，选中项保持主色容器', (tester) async {
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-tasks')),
    );
    await tester.pumpAndSettle();

    Color? backgroundOf(String section) {
      final item = find.byKey(ValueKey('business-nav-$section'));
      final container = tester.widget<AnimatedContainer>(
        find
            .descendant(of: item, matching: find.byType(AnimatedContainer))
            .first,
      );
      return (container.decoration as BoxDecoration?)?.color;
    }

    final theme = Theme.of(tester.element(find.text('RuoQi-Business')));
    expect(backgroundOf('tasks'), Colors.transparent);

    final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await gesture.addPointer(
      location: tester.getCenter(
        find.byKey(const ValueKey('business-nav-tasks')),
      ),
    );
    await tester.pumpAndSettle();
    expect(backgroundOf('tasks'), Colors.transparent);
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('business-nav-tasks')),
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
                  of: find.byKey(const ValueKey('business-nav-tasks')),
                  matching: find.byType(InkWell),
                )
                .first,
          )
          .hoverColor,
      Colors.transparent,
    );

    await gesture.moveTo(
      tester.getCenter(
        find.byKey(const ValueKey('business-nav-participation')),
      ),
    );
    await tester.pumpAndSettle();
    expect(backgroundOf('participation'), theme.colorScheme.primaryContainer);
    expect(
      tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(const ValueKey('business-nav-participation')),
              matching: find.text('工作台'),
            ),
          )
          .style
          ?.color,
      theme.colorScheme.onPrimaryContainer,
    );
    await gesture.removePointer();
  });

  testWidgets('控制台主题页切换强调色并应用到整个业务端', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-theme')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-theme')));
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
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-profile')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-profile')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('business-nav-theme')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('business-nav-theme')));
    await tester.pumpAndSettle();
    expect(find.text('当前：暗色'), findsOneWidget);
    expect(find.text('当前：青色'), findsOneWidget);
  });

  testWidgets('团队管理作为独立页面打开并可从右上角返回', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('business-nav-team')));
    await tester.pumpAndSettle();
    expect(find.text('团队'), findsWidgets);
    expect(find.text('深圳XX有限责任公司'), findsWidgets);
    expect(find.text('团队管理'), findsNothing);

    await tester.tap(find.byTooltip('团队操作').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('管理团队'));
    await tester.pumpAndSettle();

    expect(find.text('团队管理'), findsOneWidget);
    expect(find.text('团队项目'), findsWidgets);
    expect(find.byTooltip('返回团队列表'), findsOneWidget);

    await tester.tap(find.byTooltip('返回团队列表'));
    await tester.pumpAndSettle();
    expect(find.text('团队管理'), findsNothing);
    expect(find.text('深圳XX有限责任公司'), findsWidgets);
  });

  testWidgets('入口卡片在弹窗内打开对应原型', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('TOS店铺'));
    await tester.pumpAndSettle();

    // 弹窗 = 控制台顶栏（标题 + 返回工作台）+ 原型正文
    expect(find.text('TOS店铺 PC — 店铺中心'), findsOneWidget);
    expect(find.byTooltip('返回工作台'), findsOneWidget);
    expect(_currentLocation(tester), '/business/apps/tos-store');

    await tester.tap(find.byIcon(Icons.radio_button_checked_rounded));
    await tester.pumpAndSettle();
    expect(find.text('TOS店铺 PC — 店铺中心'), findsNothing);
    expect(find.text('工作台'), findsWidgets);
    expect(_currentLocation(tester), '/business/workbench');
  });

  testWidgets('默认浅色，顶栏背景模式切到暗色', (tester) async {
    await tester.pumpWidget(const BusinessApp());

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );
    await tester.tap(find.byTooltip('暗色'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );
  });

  testWidgets('顶栏账户菜单展示当前账号并可退出登录', (tester) async {
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    expect(find.text('apm001'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('Tospino'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('topbar-account-menu')));
    await tester.pumpAndSettle();
    expect(find.text('退出登录'), findsOneWidget);

    await tester.tap(find.text('退出登录'));
    await tester.pumpAndSettle();
    expect(find.text('已退出登录'), findsOneWidget);
  });

  testWidgets('控制台顶栏应用菜单可切换业务应用', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const BusinessApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('TOS店铺'));
    await tester.pumpAndSettle();
    expect(find.text('TOS店铺 PC — 店铺中心'), findsOneWidget);
    expect(find.byTooltip('切换应用'), findsOneWidget);
    expect(find.text('RuoQi-Business'), findsOneWidget);
    expect(find.text('RuoQi'), findsNothing);

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, 'TMS商家'), findsNothing);
    expect(find.widgetWithText(MenuItemButton, 'TOS广告主'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, 'TOS店铺'), findsOneWidget);
    expect(find.widgetWithText(MenuItemButton, '团队管理'), findsOneWidget);
    await tester.tap(find.widgetWithText(MenuItemButton, 'TOS广告主'));
    await tester.pumpAndSettle();
    expect(find.text('TOS广告主 PC — IDM 租户业务'), findsOneWidget);
    expect(find.text('TOS店铺 PC — 店铺中心'), findsNothing);

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(MenuItemButton, 'TOS店铺'));
    await tester.pumpAndSettle();
    expect(find.text('TOS店铺 PC — 店铺中心'), findsOneWidget);

    await tester.tap(find.byTooltip('切换应用'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('console-app-option-2')));
    await tester.pumpAndSettle();
    expect(
      _currentLocation(tester),
      '/business/team-manage/projects/vugtueanfc',
    );
    expect(find.text('团队管理'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-management-nav-0')), findsOneWidget);
  });

  testWidgets('亮色和暗色主题默认使用紫色强调色', (tester) async {
    await tester.pumpWidget(const BusinessApp());

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    const purple = Color(0xFF9333EA);
    expect(app.theme!.colorScheme.primary, purple);
    expect(app.darkTheme!.colorScheme.primary, purple);
  });

  testWidgets('根地址重定向到工作台', (tester) async {
    await tester.pumpWidget(const BusinessApp(initialLocation: '/'));
    await tester.pumpAndSettle();

    expect(find.text('工作台'), findsWidgets);
    expect(_currentLocation(tester), '/business/workbench');
    expect(tester.takeException(), isNull);
  });

  testWidgets('深链接可恢复团队角色权限页面', (tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const BusinessApp(
        initialLocation: '/business/team-manage/roles/gyertywr5te',
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('团队管理'), findsOneWidget);
    expect(find.text('角色权限'), findsWidgets);
    expect(find.text('项目管理员'), findsWidgets);
    expect(_currentLocation(tester), '/business/team-manage/roles/gyertywr5te');
    expect(tester.takeException(), isNull);
  });
}
