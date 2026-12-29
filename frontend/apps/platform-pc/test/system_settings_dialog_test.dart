import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/system/shared/exchange_rate_channel_controller.dart';
import 'package:ruoqi_platform_pc/system/shared/timezone_catalog_controller.dart';
import 'package:ruoqi_platform_pc/system/system_settings_dialog.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

const _channelLabels = [
  '身份渠道',
  '电子邮件',
  '短信渠道',
  'OTT渠道',
  '支付渠道',
  '付款渠道',
  '时区渠道',
  '汇率渠道',
  '税率合规渠道',
  '翻译渠道',
  'OCR渠道',
  'AI渠道',
  '推送渠道',
  'Webhook',
  '地理编码渠道',
  '物流渠道',
  '电商平台集成渠道',
  'ERP/CRM系统渠道',
  '其他渠道',
];

void main() {
  Future<void> openDialog(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    SystemSettingsDialog.show(tester.element(find.byType(SizedBox)));
    await tester.pumpAndSettle();
  }

  Future<void> openChannelPage(WidgetTester tester, String page) async {
    await tester.tap(find.text('渠道').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(page).hitTestable().first);
    await tester.pumpAndSettle();
  }

  Future<void> tapMenuRow(
    WidgetTester tester, {
    required String name,
    required String parent,
    required String path,
  }) async {
    final row = find.byKey(ValueKey('menu-row-content-$name|$parent|$path'));
    await tester.tap(
      find.descendant(of: row, matching: find.text(name)).hitTestable().first,
    );
    await tester.pumpAndSettle();
  }

  // 找到位于顶部导航栏（y < 65）内的指定文本。
  bool inTopBar(WidgetTester tester, String label) {
    for (final e in find.text(label).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.top < 65) {
        return true;
      }
    }
    return false;
  }

  // 找到位于左侧导航栏（x < 300 且 y > 顶栏高度 56）内的指定文本。
  bool inSidebar(WidgetTester tester, String label) {
    for (final e in find.text(label).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.left < 300 && rect.top > 60) {
        return true;
      }
    }
    return false;
  }

  // 找到位于内容区（左侧菜单 300px 之外）内的指定文本。
  bool inContent(WidgetTester tester, String label) {
    for (final e in find.text(label).evaluate()) {
      final box = e.renderObject! as RenderBox;
      final rect = box.localToGlobal(Offset.zero) & box.size;
      if (rect.left >= 300 && rect.top > 60) {
        return true;
      }
    }
    return false;
  }

  // 在内容区（x≥300）内向下滚动，露出下方内容。
  Future<void> scrollContent(WidgetTester tester, {int times = 1}) async {
    for (var i = 0; i < times; i++) {
      await tester.dragFrom(const Offset(900, 600), const Offset(0, -600));
      await tester.pumpAndSettle();
    }
  }

  Future<void> scrollContentTo(
    WidgetTester tester,
    Finder target, {
    int maxScrolls = 12,
  }) async {
    for (var i = 0; i < maxScrolls; i++) {
      if (target.evaluate().isNotEmpty) {
        await tester.ensureVisible(target.first);
        await tester.pumpAndSettle();
        return;
      }
      await scrollContent(tester);
    }
    expect(target, findsWidgets);
  }

  Future<void> scrollContentToTop(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.dragFrom(const Offset(900, 260), const Offset(0, 700));
      await tester.pumpAndSettle();
    }
  }

  testWidgets('仅菜单板块左侧展示平台与业务应用组', (tester) async {
    await openDialog(tester);

    // 顶部导航（样式还原自 管理后台 原型）
    expect(inTopBar(tester, '管理后台'), isTrue);
    for (final tab in ['设置', '用户', '权限', '菜单', '应用域', '基础', '渠道', '语言', '日志']) {
      expect(inTopBar(tester, tab), isTrue, reason: '顶部 Tab 应有 $tab');
    }
    final exit = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    expect(exit.top, lessThan(65), reason: '返回工作台图标应位于顶部导航栏');
    // 默认 设置 板块保持普通二级菜单。
    for (final item in ['通用', '本地化', '编码规则', '验证消息', '身份认证']) {
      expect(inSidebar(tester, item), isTrue, reason: '设置侧栏应有 $item');
    }
    expect(
      tester.getTopLeft(find.text('验证消息').hitTestable().first).dy,
      greaterThan(tester.getTopLeft(find.text('编码规则').hitTestable().first).dy),
      reason: '验证消息应位于编码规则下方',
    );
    expect(
      tester.getTopLeft(find.text('身份认证').hitTestable().first).dy,
      greaterThan(tester.getTopLeft(find.text('验证消息').hitTestable().first).dy),
      reason: '身份认证应位于验证消息下方',
    );
    for (final channel in _channelLabels) {
      expect(inSidebar(tester, channel), isFalse, reason: '设置侧栏不应有 $channel');
    }

    await tester.tap(find.text('渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inSidebar(tester, '通用'), isFalse);
    for (final channel in _channelLabels) {
      expect(inSidebar(tester, channel), isTrue, reason: '渠道侧栏应有 $channel');
    }
    for (var index = 1; index < _channelLabels.length; index++) {
      final previous = tester.getTopLeft(
        find.text(_channelLabels[index - 1]).hitTestable().first,
      );
      final current = tester.getTopLeft(
        find.text(_channelLabels[index]).hitTestable().first,
      );
      expect(
        current.dy,
        greaterThan(previous.dy),
        reason: '${_channelLabels[index]} 应位于 ${_channelLabels[index - 1]} 下方',
      );
    }
    expect(find.text('搜索菜单'), findsOneWidget);
    expect(find.text('应用组'), findsNothing);
    expect(tester.takeException(), isNull);

    // 进入 菜单 板块后，左侧才切换为应用组。
    await tester.tap(find.text('菜单').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('应用组'), findsNothing);
    expect(find.text('搜索应用'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('application-group-platform')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('application-group-business')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('application-app-platform-system')),
      findsOneWidget,
    );
    for (final appId in [
      'platform-workbench',
      'platform-team',
      'platform-operations',
      'platform-wms',
      'business-workbench',
      'business-team',
      'business-tos-store',
    ]) {
      expect(
        find.byKey(ValueKey('application-app-$appId')),
        findsOneWidget,
        reason: '应用清单应包含 $appId',
      );
    }
    expect(find.text('工作台'), findsNWidgets(2));
    expect(find.text('团队管理'), findsNWidgets(2));
    expect(find.text('TOS店铺'), findsOneWidget);
    expect(inSidebar(tester, '通用'), isFalse);

    // 离开菜单板块后恢复普通菜单。
    await tester.tap(find.text('用户').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inSidebar(tester, '用户'), isTrue);
    expect(inSidebar(tester, '角色'), isTrue);
    expect(inSidebar(tester, '身份渠道'), isFalse);
    expect(find.text('搜索菜单'), findsOneWidget);

    // 切换到 日志：侧栏变为 4 个日志项。
    await tester.tap(find.text('日志').hitTestable().first);
    await tester.pumpAndSettle();
    for (final item in ['验证日志', '操作日志', '登录日志', '支付日志']) {
      expect(inSidebar(tester, item), isTrue, reason: '日志侧栏应有 $item');
    }
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('权限 板块隐藏通用左菜单，角色左侧栏位于最左侧', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('权限').hitTestable().first);
    await tester.pumpAndSettle();
    // 权限板块不受菜单页应用组导航影响，角色栏位于最左侧。
    expect(find.text('应用组'), findsNothing);
    expect(inSidebar(tester, '权限'), isFalse);
    expect(inSidebar(tester, 'Administrators'), isTrue);
    expect(find.text('一级菜单'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('菜单管理提供菜单树、工具栏与右侧编辑面板', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('菜单').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('搜索名称、路径或权限标识'), findsOneWidget);
    expect(find.text('展开全部'), findsOneWidget);
    expect(find.text('收起全部'), findsOneWidget);
    expect(find.text('从左侧点击一个菜单开始编辑'), findsOneWidget);
    expect(
      find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('menu-drag-handle-');
      }),
      findsWidgets,
    );
    expect(find.byIcon(Icons.drag_indicator_rounded), findsWidgets);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('未翻译'), findsWidgets);
    for (final column in ['图标', '组件路径', '权限标识', '网页URL']) {
      expect(find.text(column), findsOneWidget, reason: '菜单表应保留 $column 列');
    }

    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('中文').last);
    await tester.pumpAndSettle();
    expect(find.text('未翻译'), findsNothing);

    await tapMenuRow(tester, name: '用户', parent: '根目录', path: '/users');
    expect(find.text('编辑菜单'), findsOneWidget);
    expect(find.text('菜单基础信息'), findsOneWidget);
    expect(find.text('菜单名称多语言'), findsOneWidget);
    expect(find.text('显示与行为'), findsOneWidget);
    expect(find.text('路由信息'), findsOneWidget);
    expect(find.widgetWithText(TextButton, '取消'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '确认'), findsOneWidget);
    final languageLabels = [
      'CN · 中文',
      'EN · English',
      'VI · Tiếng Việt',
      'FR · Français',
    ];
    final languageLefts = [
      for (final label in languageLabels)
        tester.getTopLeft(find.text(label)).dx,
    ];
    expect(
      languageLefts.every((left) => (left - languageLefts.first).abs() < 0.5),
      isTrue,
      reason: '多语言字段应独立纵向排列在同一列',
    );
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('菜单新增按类型展示字段，删除提供二次确认', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('菜单').hitTestable().first);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, '新增'));
    await tester.pumpAndSettle();
    expect(find.text('添加'), findsOneWidget);
    expect(find.text('* 上级区域'), findsOneWidget);
    expect(find.text('* 菜单名称'), findsOneWidget);
    expect(find.text('顶菜单'), findsWidgets);

    await tester.tap(find.text('按钮').last);
    await tester.pumpAndSettle();
    expect(find.text('* 权限标识'), findsWidgets);
    await tester.tap(find.byTooltip('关闭'));
    await tester.pumpAndSettle();

    await tapMenuRow(tester, name: '用户', parent: '根目录', path: '/users');
    await tester.drag(
      find.byKey(const ValueKey('menu-table-horizontal-scroll')),
      const Offset(-620, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('menu-row-actions-用户|根目录|/users')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除'));
    await tester.pumpAndSettle();
    expect(find.text('删除这个菜单？'), findsOneWidget);
    expect(find.textContaining('子菜单资料将一同删除'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, '否'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, '是'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, '否'));
    await tester.pumpAndSettle();
    expect(find.text('删除这个菜单？'), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('菜单上级选择支持搜索', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('菜单').hitTestable().first);
    await tester.pumpAndSettle();
    await tapMenuRow(tester, name: '用户', parent: '根目录', path: '/users');

    await tester.tap(find.byKey(const ValueKey('menu-parent-selector')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('menu-parent-search')), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('menu-parent-search')),
      '设置',
    );
    await tester.pumpAndSettle();
    expect(find.widgetWithText(MenuItemButton, '设置'), findsOneWidget);
    await tester.tap(find.widgetWithText(MenuItemButton, '设置'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('menu-parent-selector')),
        matching: find.text('设置'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('菜单行可通过移动手柄拖动排序', (tester) async {
    final semantics = tester.ensureSemantics();
    await openDialog(tester);
    await tester.tap(find.text('菜单').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(OutlinedButton, '收起全部'));
    await tester.pumpAndSettle();

    double rowTop(String name) {
      final row = find.byWidgetPredicate((widget) {
        final key = widget.key;
        return key is ValueKey<String> &&
            key.value.startsWith('menu-row-content-$name|');
      });
      return tester.getTopLeft(row).dy;
    }

    expect(rowTop('设置'), lessThan(rowTop('用户')));
    final drag = await tester.startGesture(
      tester.getCenter(
        find.byWidgetPredicate((widget) {
          final key = widget.key;
          return key is ValueKey<String> &&
              key.value.startsWith('menu-drag-handle-');
        }).first,
      ),
    );
    for (var step = 0; step < 10; step++) {
      await drag.moveBy(const Offset(0, 15));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(rowTop('用户'), lessThan(rowTop('设置')));
    expect(find.text('菜单顺序已更新'), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
    tester.view.reset();
  });

  testWidgets('内容区按页面实际边界裁切，关键元素不被裁掉', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('渠道').hitTestable().first);
    await tester.pumpAndSettle();
    // 短信渠道页的卡片从画布 x=250 开始，旧固定裁切会切掉左边 10px
    await tester.tap(find.text('短信渠道').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inContent(tester, '阿里云短信'), isTrue);
    expect(tester.takeException(), isNull);

    // 时区 页右上角 编辑 按钮位于 y=138，旧裁切会切掉顶部
    await tester.tap(find.text('基础').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('UTC').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inContent(tester, '编辑'), isTrue);
    expect(tester.takeException(), isNull);

    // 编码规则 页标题从 x=244 开始，旧裁切会切掉左侧
    await tester.tap(find.text('设置').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('编码规则').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inContent(tester, '编码规则'), isTrue);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('点击左侧导航项切换内容区且不抛异常', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('基础').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inSidebar(tester, '货币'), isTrue);
    expect(inSidebar(tester, '导入地区'), isFalse);
    await tester.tap(find.text('地区&国家').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inContent(tester, '导入地区'), isTrue);
    await tester.tap(find.text('货币').hitTestable().first);
    await tester.pumpAndSettle();
    expect(inSidebar(tester, '汇率'), isTrue);
    await tester.tap(find.text('汇率').hitTestable().first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('长页面按宽度适配显示，不再被整体缩小', (tester) async {
    await openDialog(tester);

    // 本地化 页内容很高（2776px），旧实现会缩到 30% 左右看不清
    await tester.tap(find.text('本地化').hitTestable().first);
    await tester.pumpAndSettle();

    final textFinder = find.text('默认语言');
    expect(textFinder, findsWidgets);
    final box = textFinder.evaluate().first.renderObject! as RenderBox;
    final size = box.size;
    // 内容按宽度适配后字号应接近原始设计尺寸（14px * 缩放），不会被缩成几像素
    expect(size.height, greaterThanOrEqualTo(14), reason: '本地化内容不应被整体缩小');
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-其他渠道 不重复展示已有独立页面的渠道', (tester) async {
    await openDialog(tester);

    await openChannelPage(tester, '其他渠道');

    expect(inContent(tester, '其他渠道'), isTrue);
    expect(find.text('配置未归属到短信、邮件、OTT、支付和登录页面的第三方平台。'), findsOneWidget);
    expect(find.text('暂无其他渠道'), findsOneWidget);
    expect(find.text('短信、电子邮件、OTT、支付和登录相关渠道请前往各自配置页面。'), findsOneWidget);
    for (final duplicate in [
      '阿里云短信',
      'CIAM 默认通知邮箱',
      'WhatsApp 通知',
      'Telegram 消息机器人',
      '支付宝（中国大陆）',
      '短信验证码登录',
      'IANA Time Zone Database',
    ]) {
      expect(
        find.text(duplicate),
        findsNothing,
        reason: '$duplicate 已有独立页面，不应在其他渠道重复展示',
      );
    }
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-时区渠道 可在线获取更新并跳转到时区数据库', (tester) async {
    TimeZoneCatalogController.instance.resetPrototypeCatalog();
    await openDialog(tester);

    await openChannelPage(tester, '时区渠道');

    expect(inContent(tester, '时区渠道'), isTrue);
    expect(find.text('共 2 个'), findsOneWidget);
    expect(find.text('IANA Time Zone Database'), findsOneWidget);
    expect(find.text('企业内网 IANA 镜像'), findsOneWidget);
    expect(find.text('https://www.iana.org/time-zones'), findsOneWidget);
    expect(
      find.text('https://data.iana.org/time-zones/tzdata-latest.tar.gz'),
      findsOneWidget,
    );
    expect(
      find.text('https://mirror.example.com/time-zones/tzdata-latest.tar.gz'),
      findsOneWidget,
    );
    expect(find.text('渠道编码 iana_tzdb · 适配器 iana'), findsOneWidget);
    expect(find.text('渠道编码 iana_mirror · 适配器 iana'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('timezone-channel-activate-iana_mirror')),
      findsNothing,
    );
    expect(find.text('2026d'), findsOneWidget);

    await tester.tap(find.text('在线获取更新').hitTestable().first);
    await tester.pumpAndSettle();
    expect(find.text('同步时区数据库'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '同步'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('2026f'), findsOneWidget);
    expect(
      find.textContaining('已从 IANA Time Zone Database 获取 2026f'),
      findsOneWidget,
    );

    await tester.tap(find.text('基础').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('时区数据库').hitTestable().first);
    await tester.pumpAndSettle();

    expect(inContent(tester, '时区数据库'), isTrue);
    expect(find.text('当前·时区渠道'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, '更换'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('timezone-database-channel-value')),
      findsOneWidget,
    );
    expect(find.text('查看时区渠道'), findsNothing);
    expect(
      find.byKey(const ValueKey('timezone-database-channel-view')),
      findsOneWidget,
    );
    expect(find.text('Asia/Shanghai'), findsOneWidget);
    expect(find.text('北京 / 上海'), findsOneWidget);
    expect(find.text('IANA Time Zone Database'), findsOneWidget);
    expect(find.textContaining('2026f'), findsWidgets);

    await tester.tap(
      find.byKey(const ValueKey('timezone-database-channel-view')),
    );
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('timezone-database-channel-dialog')),
      findsOneWidget,
    );
    expect(find.text('更换时区渠道'), findsOneWidget);
    final mirrorOption = find
        .byKey(const ValueKey('timezone-database-channel-option-iana_mirror'))
        .hitTestable()
        .first;
    await tester.tap(mirrorOption);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('timezone-database-channel-apply')),
    );
    await tester.pumpAndSettle();

    expect(find.text('企业内网 IANA 镜像'), findsOneWidget);
    expect(find.textContaining('2026b'), findsWidgets);
    expect(find.textContaining('已切换时区数据库渠道为 企业内网 IANA 镜像'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-汇率渠道 支持在线更新并在汇率页选择渠道', (tester) async {
    ExchangeRateChannelController.instance.resetPrototypeCatalog();
    await openDialog(tester);

    await openChannelPage(tester, '汇率渠道');

    expect(inContent(tester, '汇率渠道'), isTrue);
    expect(find.text('共 2 个'), findsOneWidget);
    expect(find.text('Xe Currency Data'), findsOneWidget);
    expect(find.text('欧洲央行参考汇率'), findsOneWidget);
    expect(find.text('https://www.xe.com'), findsOneWidget);
    expect(
      find.text(
        'https://www.ecb.europa.eu/stats/eurofxref/eurofxref-daily.xml',
      ),
      findsOneWidget,
    );
    expect(find.text('渠道编码 xe · 适配器 xe'), findsOneWidget);
    expect(find.text('渠道编码 ecb · 适配器 ecb'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('exchange-rate-channel-sync-xe')),
    );
    await tester.pumpAndSettle();
    expect(find.text('更新汇率渠道'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, '更新'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('2026.12.28'), findsOneWidget);
    expect(
      find.textContaining('已从 Xe Currency Data 更新 125 条汇率数据'),
      findsOneWidget,
    );

    await tester.tap(find.text('基础').hitTestable().first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('汇率').hitTestable().first);
    await tester.pumpAndSettle();

    expect(inContent(tester, '汇率'), isTrue);
    expect(find.text('当前·汇率渠道'), findsOneWidget);
    expect(find.text('Xe Currency Data'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('exchange-rate-channel-view')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('exchange-rate-channel-view')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('exchange-rate-channel-dialog')),
      findsOneWidget,
    );
    await tester.tap(
      find
          .byKey(const ValueKey('exchange-rate-channel-option-ecb'))
          .hitTestable()
          .first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('exchange-rate-channel-apply')));
    await tester.pumpAndSettle();

    expect(find.text('欧洲央行参考汇率'), findsOneWidget);
    expect(find.textContaining('版本 2026.12.26 · 42 条汇率数据'), findsOneWidget);
    expect(find.textContaining('已切换汇率渠道为 欧洲央行参考汇率'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('新增渠道路由均规范化到渠道板块', (tester) async {
    const routes = {
      'push-channel': '推送渠道',
      'payout-channel': '付款渠道',
      'webhook': 'Webhook',
      'logistics-channel': '物流渠道',
      'geocoding-channel': '地理编码渠道',
      'tax-compliance-channel': '税率合规渠道',
      'ecommerce-platform-channel': '电商平台集成渠道',
      'erp-crm-channel': 'ERP/CRM系统渠道',
      'translation-channel': '翻译渠道',
      'ocr-channel': 'OCR渠道',
      'ai-channel': 'AI渠道',
    };
    for (final routeId in routes.keys) {
      expect(
        systemSettingsLocation('settings', routeId),
        '/platform/system/channels/$routeId',
      );
    }
    expect(
      systemSettingsLocation('settings', 'auth-login'),
      '/platform/system/channels/identity-auth',
    );
    expect(
      systemSettingsLocation('settings', 'sso-channel'),
      '/platform/system/channels/identity-auth',
    );
  });

  testWidgets('新增扩展渠道页面均可正常打开', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('渠道').hitTestable().first);
    await tester.pumpAndSettle();

    const pages = {
      '推送渠道': 'Firebase Cloud Messaging',
      '付款渠道': 'Stripe Payouts',
      'Webhook': '订单事件 Webhook',
      '物流渠道': 'DHL',
      '地理编码渠道': 'Mapbox',
      '税率合规渠道': 'Avalara',
      '电商平台集成渠道': 'Amazon',
      'ERP/CRM系统渠道': 'SAP',
      '翻译渠道': 'DeepL',
      'OCR渠道': 'Tesseract',
      'AI渠道': 'OpenAI',
    };
    for (final entry in pages.entries) {
      await tester.tap(find.text(entry.key).hitTestable().first);
      await tester.pumpAndSettle();
      expect(
        inContent(tester, entry.key),
        isTrue,
        reason: '${entry.key} 页面应正常展示',
      );
      expect(find.text('支持的服务商'), findsOneWidget);
      expect(find.text(entry.value), findsOneWidget);
      expect(tester.takeException(), isNull, reason: '${entry.key} 页面不应出现布局异常');
    }
    tester.view.reset();
  });

  testWidgets('设置-验证消息 展示业务页并可打开设置弹窗', (tester) async {
    await openDialog(tester);

    // 左侧菜单切到 验证消息（业务静态页）
    await tester.tap(find.text('验证消息').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('配置各类验证消息的通知模板与发送渠道。'), findsOneWidget);
    expect(find.text('通用验证'), findsOneWidget);
    expect(find.text('默认'), findsOneWidget);
    expect(find.text('继承通用验证'), findsNWidgets(4));
    expect(find.text('验证码登录'), findsWidgets);
    expect(find.text('邀请用户'), findsWidgets);
    expect(find.text('电子邮件 · CIAM'), findsWidgets);
    expect(find.text('短信 · 阿里云 · P1'), findsWidgets);

    // 点击第一张卡片的 设置 按钮，打开设置弹窗
    final cardButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(cardButtons, findsNWidgets(6));
    await tester.tap(cardButtons.first);
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('发送渠道'), findsOneWidget);
    expect(inDialog('点击卡片切换配置，开关控制该渠道是否参与发送。'), findsOneWidget);
    expect(inDialog('电子邮件'), findsOneWidget);
    expect(inDialog('短信'), findsOneWidget);
    expect(inDialog('OTT消息'), findsOneWidget);
    expect(inDialog('电子邮件模板'), findsOneWidget);
    expect(inDialog('主题'), findsOneWidget);
    expect(inDialog('发件人'), findsOneWidget);
    expect(inDialog('发送邮箱渠道'), findsOneWidget);
    expect(inDialog('CIAM · email@yourcompany.com'), findsOneWidget);
    expect(inDialog('短信模板与优先级'), findsNothing);
    expect(inDialog('OTT消息渠道'), findsNothing);
    expect(inDialog('模板名称*'), findsNothing);
    expect(inDialog('消息内容*'), findsNothing);

    Switch groupSwitch(String group) {
      return tester.widget<Switch>(
        find.byKey(ValueKey('verification-channel-switch-$group')),
      );
    }

    expect(groupSwitch('email').value, isTrue);
    expect(groupSwitch('sms').value, isTrue);
    expect(groupSwitch('ott').value, isFalse);

    await tester.tap(
      find.byKey(const ValueKey('verification-email-channel-default')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Marketing · marketing@yourcompany.com').last);
    await tester.pumpAndSettle();
    expect(inDialog('Marketing · marketing@yourcompany.com'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('verification-channel-card-sms')),
    );
    await tester.pumpAndSettle();
    expect(inDialog('短信模板与优先级'), findsOneWidget);
    expect(inDialog('腾讯云短信'), findsOneWidget);
    expect(inDialog('阿里云短信'), findsOneWidget);
    expect(inDialog('Arkesel'), findsOneWidget);
    expect(inDialog('模板 ID*'), findsOneWidget);
    expect(inDialog('当前发送顺序：阿里云短信 P1'), findsOneWidget);

    int smsPriority(String provider) {
      return tester
          .widget<DropdownButton<int>>(
            find.byKey(ValueKey('verification-sms-priority-$provider')),
          )
          .value!;
    }

    Finder channelSwitch(String label) => find.descendant(
      of: dialog,
      matching: find.widgetWithText(SwitchListTile, label),
    );
    expect(
      tester.widget<SwitchListTile>(channelSwitch('腾讯云短信')).value,
      isFalse,
    );
    expect(tester.widget<SwitchListTile>(channelSwitch('阿里云短信')).value, isTrue);
    expect(
      tester.widget<SwitchListTile>(channelSwitch('Arkesel')).value,
      isFalse,
    );
    expect(smsPriority('tencent'), 2);
    expect(smsPriority('aliyun'), 1);
    expect(smsPriority('arkesel'), 3);

    await tester.tap(
      find.byKey(const ValueKey('verification-sms-priority-tencent')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('1').last);
    await tester.pumpAndSettle();
    expect(smsPriority('tencent'), 1);
    expect(smsPriority('aliyun'), 2);

    await tester.tap(channelSwitch('腾讯云短信'));
    await tester.pumpAndSettle();
    expect(inDialog('腾讯云短信模板'), findsOneWidget);
    expect(inDialog('模板 ID*'), findsNWidgets(2));
    expect(inDialog('当前发送顺序：腾讯云短信 P1 → 阿里云短信 P2'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('verification-channel-card-ott')),
    );
    await tester.pumpAndSettle();
    expect(inDialog('OTT消息未启用，开启上方开关后再配置模板。'), findsOneWidget);
    expect(inDialog('WhatsApp'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('verification-channel-switch-ott')),
    );
    await tester.pumpAndSettle();
    expect(groupSwitch('ott').value, isTrue);
    expect(inDialog('OTT消息渠道'), findsOneWidget);
    expect(inDialog('WhatsApp'), findsOneWidget);
    expect(inDialog('Telegram'), findsOneWidget);
    expect(inDialog('模板名称*'), findsOneWidget);
    expect(inDialog('语言代码*'), findsOneWidget);

    await tester.ensureVisible(channelSwitch('Telegram'));
    await tester.pumpAndSettle();
    await tester.tap(channelSwitch('Telegram'));
    await tester.pumpAndSettle();
    expect(inDialog('消息内容*'), findsOneWidget);
    expect(
      find.descendant(of: dialog, matching: find.textContaining('场景变量：用户账号')),
      findsOneWidget,
    );
    expect(inDialog('保存修改'), findsOneWidget);
    expect(inDialog('取消'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('验证场景默认继承通用验证并可切换独立配置', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('验证消息').hitTestable().first);
    await tester.pumpAndSettle();

    final loginCard = find.ancestor(
      of: find.text('验证码登录'),
      matching: find.byType(Card),
    );
    await tester.tap(find.descendant(of: loginCard, matching: find.text('设置')));
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('验证码登录 设置'), findsOneWidget);
    expect(inDialog('配置方式'), findsOneWidget);
    expect(inDialog('继承通用验证'), findsOneWidget);
    expect(inDialog('独立配置'), findsOneWidget);
    expect(inDialog('当前继承「通用验证」'), findsOneWidget);
    expect(inDialog('发送渠道'), findsNothing);
    expect(inDialog('电子邮件 · CIAM'), findsWidgets);
    expect(inDialog('短信 · 阿里云 · P1'), findsWidgets);

    await tester.tap(inDialog('独立配置'));
    await tester.pumpAndSettle();
    expect(inDialog('发送渠道'), findsOneWidget);
    expect(inDialog('电子邮件模板'), findsOneWidget);
    expect(inDialog('短信模板与优先级'), findsNothing);

    await tester.tap(inDialog('继承通用验证'));
    await tester.pumpAndSettle();
    expect(inDialog('当前继承「通用验证」'), findsOneWidget);
    expect(inDialog('发送渠道'), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('邀请用户默认只启用电子邮件，可单独开启其他渠道', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('验证消息').hitTestable().first);
    await tester.pumpAndSettle();

    final cardButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    await tester.tap(cardButtons.last);
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(
      find.descendant(of: dialog, matching: find.textContaining('我们邀请您加入')),
      findsOneWidget,
    );
    expect(inDialog('电子邮件'), findsOneWidget);
    expect(inDialog('短信'), findsOneWidget);
    expect(inDialog('OTT消息'), findsOneWidget);
    Switch groupSwitch(String group) {
      return tester.widget<Switch>(
        find.byKey(ValueKey('verification-channel-switch-$group')),
      );
    }

    expect(groupSwitch('email').value, isTrue);
    expect(groupSwitch('sms').value, isFalse);
    expect(groupSwitch('ott').value, isFalse);
    expect(inDialog('短信模板与优先级'), findsNothing);
    expect(inDialog('腾讯云短信'), findsNothing);

    await tester.tap(
      find.byKey(const ValueKey('verification-channel-switch-sms')),
    );
    await tester.pumpAndSettle();
    expect(inDialog('短信模板与优先级'), findsOneWidget);
    expect(inDialog('腾讯云短信'), findsOneWidget);
    expect(inDialog('阿里云短信'), findsOneWidget);
    expect(inDialog('Arkesel'), findsOneWidget);
    expect(inDialog('模板 ID*'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('verification-sms-priority-aliyun')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('邀请链接：\${Invite Link}'),
      ),
      findsOneWidget,
    );
    await tester.tap(inDialog('保存修改'));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('verification-save-error')),
      findsOneWidget,
    );
    expect(find.textContaining('阿里云短信已启用，请填写模板 ID'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, '模板 ID*'), '326565');
    await tester.tap(inDialog('保存修改'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsContentPanel), findsNothing);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-短信渠道 展示业务页并可打开阿里云配置弹窗', (tester) async {
    await openDialog(tester);

    await openChannelPage(tester, '短信渠道');

    expect(find.text('配置短信服务商与发送渠道。'), findsOneWidget);
    expect(find.text('阿里云短信'), findsWidgets);
    expect(find.text('套餐余量：请前往阿里云控制台查看'), findsOneWidget);

    final settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(settingButtons, findsOneWidget);
    await tester.tap(settingButtons.first);
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    // 面板与内容区同尺寸：左侧菜单 300、顶栏 56 之外的部分。
    final rect = tester.getRect(dialog);
    expect(rect.left, 300);
    expect(rect.top, 56);
    expect(rect.width, 1600 - 300);
    expect(rect.height, 1000 - 56);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('AccessKeyID*'), findsOneWidget);
    expect(inDialog('AccessKeySecret*'), findsOneWidget);
    expect(inDialog('短信签名'), findsOneWidget);
    expect(
      find.textContaining('验证码、通知等发送模板由「设置 → 验证消息」按业务场景维护'),
      findsOneWidget,
    );
    expect(inDialog('绑定验证'), findsOneWidget);
    expect(inDialog('配置说明：'), findsOneWidget);
    expect(inDialog('跟随运营商'), findsOneWidget);
    expect(inDialog('指定区号'), findsOneWidget);
    expect(inDialog('国际电话区号'), findsNothing);

    // 切换为指定区号
    await tester.tap(inDialog('指定区号'));
    await tester.pumpAndSettle();
    expect(inDialog('国际电话区号'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-OTT渠道 展示 WhatsApp 与 Telegram 并可独立配置', (tester) async {
    await openDialog(tester);

    await openChannelPage(tester, 'OTT渠道');

    expect(inContent(tester, 'OTT渠道'), isTrue);
    expect(find.text('配置 WhatsApp、Telegram 等即时通讯渠道。'), findsOneWidget);
    expect(find.text('WhatsApp'), findsOneWidget);
    expect(find.text('Telegram'), findsOneWidget);
    expect(find.text('未配置'), findsNWidgets(2));
    expect(find.text('最近验证：尚未验证'), findsNWidgets(2));

    var settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(settingButtons, findsNWidgets(2));

    await tester.tap(settingButtons.first);
    await tester.pumpAndSettle();

    var dialog = find.byType(SettingsContentPanel);
    Finder inWhatsappDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inWhatsappDialog('WhatsApp 设置'), findsOneWidget);
    expect(inWhatsappDialog('启用 WhatsApp'), findsOneWidget);
    expect(inWhatsappDialog('Access Token*'), findsOneWidget);
    expect(inWhatsappDialog('Phone Number ID*'), findsOneWidget);
    expect(
      inWhatsappDialog('WhatsApp Business Account ID（WABA ID）*'),
      findsOneWidget,
    );
    expect(inWhatsappDialog('Graph API 版本*'), findsOneWidget);
    expect(inWhatsappDialog('Webhook 验证 Token*'), findsOneWidget);
    expect(inWhatsappDialog('配置说明：'), findsOneWidget);

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    await tester.tap(settingButtons.last);
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel);
    Finder inTelegramDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inTelegramDialog('Telegram 设置'), findsOneWidget);
    expect(inTelegramDialog('启用 Telegram'), findsOneWidget);
    expect(inTelegramDialog('Bot Token*'), findsOneWidget);
    expect(inTelegramDialog('Bot 用户名*'), findsOneWidget);
    expect(inTelegramDialog('Webhook 地址'), findsOneWidget);
    expect(inTelegramDialog('Webhook Secret Token'), findsOneWidget);
    expect(inTelegramDialog('配置说明：'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-支付渠道 展示四类支付渠道并可打开对应配置弹窗', (tester) async {
    await openDialog(tester);

    await openChannelPage(tester, '支付渠道');

    expect(inContent(tester, '支付渠道'), isTrue);
    expect(find.text('配置支付服务商与收款渠道。'), findsOneWidget);
    expect(find.text('支付宝（中国大陆）'), findsOneWidget);
    expect(find.text('微信支付（中国大陆）'), findsOneWidget);
    expect(find.text('支付宝国际（Alipay+）'), findsOneWidget);
    expect(find.text('微信支付国际（跨境）'), findsOneWidget);
    expect(find.text('未配置'), findsNWidgets(4));
    expect(find.text('最近验证：尚未验证'), findsNWidgets(4));

    var settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(settingButtons, findsNWidgets(4));

    await tester.tap(settingButtons.first);
    await tester.pumpAndSettle();

    var dialog = find.byType(SettingsContentPanel);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('支付宝（中国大陆） 设置'), findsOneWidget);
    expect(inDialog('启用支付宝（中国大陆）'), findsOneWidget);
    expect(inDialog('AppID*'), findsOneWidget);
    expect(inDialog('应用私钥*'), findsOneWidget);
    expect(inDialog('支付宝公钥证书'), findsOneWidget);
    expect(inDialog('异步回调地址'), findsOneWidget);
    expect(inDialog('配置说明：'), findsOneWidget);

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    await tester.tap(settingButtons.at(1));
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel);
    Finder inWechatDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inWechatDialog('微信支付（中国大陆） 设置'), findsOneWidget);
    expect(inWechatDialog('启用微信支付（中国大陆）'), findsOneWidget);
    expect(inWechatDialog('AppID*'), findsOneWidget);
    expect(inWechatDialog('商户号*'), findsOneWidget);
    expect(inWechatDialog('商户证书序列号*'), findsOneWidget);
    expect(inWechatDialog('APIv3密钥*'), findsOneWidget);
    expect(inWechatDialog('商户私钥*'), findsOneWidget);
    expect(inWechatDialog('配置说明：'), findsOneWidget);

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    await tester.tap(settingButtons.at(2));
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel);
    Finder inInternationalDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inInternationalDialog('支付宝国际（Alipay+） 设置'), findsOneWidget);
    expect(inInternationalDialog('启用支付宝国际（Alipay+）'), findsOneWidget);
    expect(inInternationalDialog('Client ID*'), findsOneWidget);
    expect(inInternationalDialog('商户账户 ID'), findsOneWidget);
    expect(inInternationalDialog('商户私钥*'), findsOneWidget);
    expect(inInternationalDialog('Antom 公钥*'), findsOneWidget);
    expect(inInternationalDialog('收单地区*'), findsOneWidget);
    expect(inInternationalDialog('结算币种*'), findsOneWidget);
    expect(inInternationalDialog('配置说明：'), findsOneWidget);

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    await tester.tap(settingButtons.last);
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel);
    Finder inWechatInternationalDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inWechatInternationalDialog('微信支付国际（跨境） 设置'), findsOneWidget);
    expect(inWechatInternationalDialog('启用微信支付国际（跨境）'), findsOneWidget);
    expect(inWechatInternationalDialog('直连模式'), findsOneWidget);
    expect(inWechatInternationalDialog('机构服务商'), findsOneWidget);
    expect(inWechatInternationalDialog('普通服务商'), findsOneWidget);
    expect(inWechatInternationalDialog('微信跨境支付商户号（mch_id）*'), findsOneWidget);
    expect(inWechatInternationalDialog('AppID*'), findsOneWidget);
    expect(inWechatInternationalDialog('APIv3密钥*'), findsOneWidget);
    expect(inWechatInternationalDialog('商户证书序列号*'), findsOneWidget);
    expect(inWechatInternationalDialog('结算币种*'), findsOneWidget);
    expect(inWechatInternationalDialog('配置说明：'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-登录与注册 配置登录方式、注册方式与账号规则', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('身份认证').hitTestable().first);
    await tester.pumpAndSettle();

    expect(inContent(tester, '身份认证'), isTrue);
    expect(find.text('全站认证方式与使用规则；连接配置由「身份渠道」管理。'), findsOneWidget);
    expect(find.text('当前认证方式'), findsOneWidget);
    expect(find.text('本地认证'), findsWidgets);
    expect(find.text('全站使用平台本地账号。'), findsOneWidget);
    expect(find.text('账号规则'), findsNothing);
    expect(find.text('账号创建与绑定规则'), findsNothing);
    expect(find.text('认证方式'), findsOneWidget);
    expect(find.text('外部认证'), findsOneWidget);
    final localAuthCard = find.byKey(const ValueKey('login-local-provider'));
    expect(localAuthCard, findsOneWidget);
    expect(
      find.descendant(of: localAuthCard, matching: find.text('当前使用')),
      findsOneWidget,
    );
    expect(find.text('登录方式'), findsNothing);
    expect(find.text('验证码 / 登录链接'), findsNothing);

    await tester.tap(
      find.descendant(of: localAuthCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();
    final localPanel = find.byType(SettingsContentPanel).last;
    expect(
      find.descendant(
        of: localPanel,
        matching: find.byKey(const ValueKey('settings-panel-back-primary')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: localPanel, matching: find.text('本地认证设置')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: localPanel, matching: find.text('登录方式')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: localPanel, matching: find.text('验证码 / 登录链接')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: localPanel, matching: find.text('账号密码登录')),
      findsOneWidget,
    );

    final verificationCard = find.ancestor(
      of: find.descendant(of: localPanel, matching: find.text('验证码 / 登录链接')),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: verificationCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();

    var dialog = find.byType(SettingsContentPanel).last;
    expect(
      find.descendant(
        of: dialog,
        matching: find.byKey(const ValueKey('settings-panel-back-nested')),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('返回')),
      findsOneWidget,
    );
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('验证码 / 登录链接 设置'), findsOneWidget);
    expect(inDialog('启用验证码登录'), findsOneWidget);
    expect(inDialog('启用登录链接'), findsOneWidget);
    expect(inDialog('验证码有效期（分钟）'), findsOneWidget);
    expect(inDialog('重发间隔（秒）'), findsOneWidget);
    expect(inDialog('最大验证次数'), findsOneWidget);
    expect(inDialog('短信'), findsNothing);
    expect(inDialog('AccessKeyID*'), findsNothing);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('「设置 → 验证消息 → 验证码登录」统一维护'),
      ),
      findsOneWidget,
    );
    expect(inDialog('前往验证消息配置'), findsOneWidget);

    final verificationLoginSwitch = find.descendant(
      of: dialog,
      matching: find.widgetWithText(SwitchListTile, '启用验证码登录'),
    );
    expect(
      tester.widget<SwitchListTile>(verificationLoginSwitch).value,
      isTrue,
    );
    await tester.tap(verificationLoginSwitch);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(verificationLoginSwitch).value,
      isFalse,
    );

    await tester.tap(inDialog('前往验证消息配置'));
    await tester.pumpAndSettle();
    expect(find.text('配置各类验证消息的通知模板与发送渠道。'), findsOneWidget);

    await tester.tap(find.text('身份认证').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('账号规则'), findsNothing);
    expect(find.text('Google授权登录'), findsNothing);
    expect(find.text('Telegram授权登录'), findsNothing);

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('login-local-provider')),
        matching: find.text('设置'),
      ),
    );
    await tester.pumpAndSettle();
    await scrollContent(tester, times: 1);
    final thirdPartyLoginCard = find.ancestor(
      of: find.text('第三方授权登录'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: thirdPartyLoginCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel).last;
    Finder inThirdPartyLoginDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inThirdPartyLoginDialog('第三方授权登录 设置'), findsOneWidget);
    expect(inThirdPartyLoginDialog('允许 Google 登录'), findsOneWidget);
    expect(inThirdPartyLoginDialog('允许 Telegram 登录'), findsOneWidget);
    expect(inThirdPartyLoginDialog('允许第三方身份绑定已有账号'), findsOneWidget);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('授权连接器凭证在「渠道 → 身份渠道」中配置'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: dialog, matching: find.byTooltip('返回')),
    );
    await tester.pumpAndSettle();

    await scrollContentTo(tester, find.text('注册方式'));
    expect(find.text('注册方式'), findsOneWidget);
    expect(find.text('注册通用策略'), findsOneWidget);
    expect(find.text('第三方授权注册'), findsOneWidget);

    final registrationPolicyCard = find.ancestor(
      of: find.text('注册通用策略'),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: registrationPolicyCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();
    dialog = find.byType(SettingsContentPanel).last;
    expect(
      find.descendant(of: dialog, matching: find.text('注册通用策略 设置')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('注册需要邀请码')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-登录与注册 账号密码与验证码登录默认开启', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('身份认证').hitTestable().first);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('login-local-provider')),
        matching: find.text('设置'),
      ),
    );
    await tester.pumpAndSettle();
    final localPanel = find.byType(SettingsContentPanel).last;
    expect(
      find.descendant(of: localPanel, matching: find.text('已启用')),
      findsNWidgets(2),
    );

    final accountPasswordCard = find.ancestor(
      of: find.descendant(of: localPanel, matching: find.text('账号密码登录')),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: accountPasswordCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();

    var dialog = find.byType(SettingsContentPanel).last;
    final accountPasswordSwitch = find.descendant(
      of: dialog,
      matching: find.widgetWithText(SwitchListTile, '允许账号密码登录'),
    );
    expect(
      tester.widget<SwitchListTile>(accountPasswordSwitch).value,
      isTrue,
      reason: '账号密码登录应默认开启',
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.byTooltip('返回')),
    );
    await tester.pumpAndSettle();

    final verificationCard = find.ancestor(
      of: find.descendant(of: localPanel, matching: find.text('验证码 / 登录链接')),
      matching: find.byType(Card),
    );
    await tester.tap(
      find.descendant(of: verificationCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel).last;
    for (final label in ['启用验证码登录', '启用登录链接']) {
      final toggle = find.descendant(
        of: dialog,
        matching: find.widgetWithText(SwitchListTile, label),
      );
      expect(
        tester.widget<SwitchListTile>(toggle).value,
        isTrue,
        reason: '$label 应默认开启',
      );
    }
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-登录与注册 同时展示本地与外部认证配置并可预先设置规则', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('身份认证').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('认证方式'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-local-provider')), findsOneWidget);
    expect(find.text('登录方式'), findsNothing);

    await scrollContentTo(tester, find.text('外部认证'));
    expect(find.text('外部认证'), findsOneWidget);
    expect(find.text('基于身份渠道 · 登录入口 · 账号映射 · 应急管理员'), findsOneWidget);
    for (final provider in ['ferrisKey', 'oidc', 'saml', 'ldap']) {
      expect(
        find.byKey(ValueKey('login-external-provider-$provider')),
        findsOneWidget,
        reason: '应始终展示 $provider 认证源配置入口',
      );
    }
    final ferrisKeyRect = tester.getRect(
      find.byKey(const ValueKey('login-external-provider-ferrisKey')),
    );
    final oidcRect = tester.getRect(
      find.byKey(const ValueKey('login-external-provider-oidc')),
    );
    expect(
      oidcRect.top,
      greaterThan(ferrisKeyRect.bottom),
      reason: '外部认证源应使用单列规则列表',
    );

    final ferrisKeyCard = find.byKey(
      const ValueKey('login-external-provider-ferrisKey'),
    );
    expect(
      find.descendant(of: ferrisKeyCard, matching: find.text('身份源未配置')),
      findsOneWidget,
    );
    await scrollContentTo(tester, ferrisKeyCard);
    for (final statusLabel in ['身份源未配置', '规则待配置']) {
      await tester.tap(
        find.descendant(of: ferrisKeyCard, matching: find.text(statusLabel)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(SettingsContentPanel),
        findsNothing,
        reason: '$statusLabel 只展示状态，不应触发配置面板',
      );
    }
    await tester.tap(
      find.descendant(of: ferrisKeyCard, matching: find.text('设置')),
    );
    await tester.pumpAndSettle();

    var dialog = find.byType(SettingsContentPanel);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('FerrisKey 使用规则'), findsOneWidget);
    expect(inDialog('统一登录入口'), findsOneWidget);
    expect(inDialog('账号创建与映射'), findsOneWidget);
    expect(inDialog('应急管理员登录'), findsOneWidget);
    expect(inDialog('启用 FerrisKey 统一登录'), findsOneWidget);
    expect(inDialog('自动跳转外部身份源'), findsOneWidget);
    expect(inDialog('首次登录自动创建账号'), findsOneWidget);
    expect(inDialog('保留本地应急管理员入口'), findsOneWidget);

    final autoRedirect = find.descendant(
      of: dialog,
      matching: find.widgetWithText(SwitchListTile, '自动跳转外部身份源'),
    );
    expect(tester.widget<SwitchListTile>(autoRedirect).value, isTrue);
    await tester.tap(autoRedirect);
    await tester.pumpAndSettle();
    expect(tester.widget<SwitchListTile>(autoRedirect).value, isFalse);

    await tester.tap(
      find.byKey(const ValueKey('login-external-provider-save-ferrisKey')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: ferrisKeyCard, matching: find.text('规则已配置')),
      findsOneWidget,
      reason: '保存子视图后，认证规则应显示已配置状态',
    );

    await scrollContentToTop(tester);
    await tester.tap(find.byKey(const ValueKey('login-global-source-change')));
    await tester.pumpAndSettle();
    expect(find.text('选择认证方式'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('login-global-source-dialog')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('login-global-source-option-external')),
    );
    await tester.pumpAndSettle();
    expect(find.text('外部认证规则'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('login-global-provider-option-ferrisKey')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('login-global-provider-option-oidc')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('login-global-provider-option-saml')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('login-global-provider-option-ldap')),
      findsOneWidget,
    );
    await tester.tap(
      find.byKey(const ValueKey('login-global-provider-option-ferrisKey')),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(
          const ValueKey('login-global-provider-option-ferrisKey'),
        ),
        matching: find.text('规则已配置'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('login-global-source-apply')));
    await tester.pumpAndSettle();

    expect(find.text('外部认证 · FerrisKey'), findsOneWidget);
    expect(find.text('全站用户统一跳转 FerrisKey 完成验证。同时保留应急管理员本地登录。'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-global-source-status')),
        matching: find.text('身份源未配置'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-global-auth-status')),
        matching: find.text('规则已配置'),
      ),
      findsOneWidget,
    );
    // 切换外部认证后，本地认证入口仍保留在同一页面。
    expect(find.text('认证方式'), findsOneWidget);
    expect(find.byKey(const ValueKey('login-local-provider')), findsOneWidget);
    expect(find.text('登录方式'), findsNothing);

    await scrollContentTo(
      tester,
      find.byKey(const ValueKey('login-external-provider-ferrisKey')),
    );
    expect(find.text('当前：FerrisKey'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-external-provider-ferrisKey')),
        matching: find.text('当前使用'),
      ),
      findsOneWidget,
    );

    await scrollContentToTop(tester);
    await tester.tap(find.byKey(const ValueKey('login-global-source-change')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const ValueKey('login-global-provider-option-oidc')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('login-global-source-apply')));
    await tester.pumpAndSettle();

    expect(find.text('外部认证 · OIDC'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-global-auth-status')),
        matching: find.text('规则待配置'),
      ),
      findsOneWidget,
    );
    await scrollContentTo(
      tester,
      find.byKey(const ValueKey('login-external-provider-oidc')),
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-external-provider-oidc')),
        matching: find.text('当前使用'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('login-external-provider-ferrisKey')),
        matching: find.text('规则已配置'),
      ),
      findsOneWidget,
      reason: '未选中的外部认证源仍保留已配置状态',
    );
    for (final provider in ['saml', 'ldap']) {
      expect(
        find.byKey(ValueKey('login-external-provider-$provider')),
        findsOneWidget,
      );
    }

    await scrollContentTo(
      tester,
      find.byKey(const ValueKey('login-configure-identity-channel')),
    );
    await tester.tap(
      find.byKey(const ValueKey('login-configure-identity-channel')),
    );
    await tester.pumpAndSettle();

    expect(inContent(tester, '身份认证渠道'), isTrue);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-登录与注册 提供 Passkey 与 MFA 登录方式设置', (tester) async {
    await openDialog(tester);
    await tester.tap(find.text('身份认证').hitTestable().first);
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(const ValueKey('login-local-provider')),
        matching: find.text('设置'),
      ),
    );
    await tester.pumpAndSettle();
    await scrollContentTo(tester, find.text('Passkey / WebAuthn'));
    expect(find.text('Passkey / WebAuthn'), findsOneWidget);
    await scrollContentTo(tester, find.text('MFA / TOTP'));
    expect(find.text('MFA / TOTP'), findsOneWidget);

    final mfaCard = find.ancestor(
      of: find.text('MFA / TOTP'),
      matching: find.byType(Card),
    );
    await tester.tap(find.descendant(of: mfaCard, matching: find.text('设置')));
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel).last;
    expect(
      find.descendant(of: dialog, matching: find.text('MFA / TOTP 设置')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('启用 MFA / TOTP')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('管理员可要求成员开启 MFA')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-身份认证渠道 提供第三方登录与企业身份源选项卡', (tester) async {
    await openDialog(tester);

    await openChannelPage(tester, '身份渠道');

    expect(inContent(tester, '身份认证渠道'), isTrue);
    for (final tab in ['第三方登录', '企业身份源 / SSO']) {
      expect(find.text(tab), findsOneWidget, reason: '应有 $tab 选项卡');
    }
    expect(find.text('全局身份源'), findsNothing);
    expect(find.text('账号密码'), findsNothing);
    expect(find.text('Passkey / WebAuthn'), findsNothing);
    expect(find.text('第三方授权连接器'), findsOneWidget);
    expect(find.text('验证码 / 登录链接'), findsNothing);
    expect(find.text('Google账号登录'), findsOneWidget);
    expect(find.text('Telegram账号登录'), findsOneWidget);

    final settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(settingButtons, findsNWidgets(2));

    await tester.tap(settingButtons.first);
    await tester.pumpAndSettle();

    var dialog = find.byType(SettingsContentPanel);
    expect(
      find.descendant(of: dialog, matching: find.text('客户ID')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('保存配置')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('启用 Google账号登录')),
      findsNothing,
    );

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: find.byType(Card), matching: find.text('设置')).last,
    );
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel);
    Finder inTelegramLoginDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inTelegramLoginDialog('Telegram账号登录 设置'), findsOneWidget);
    expect(inTelegramLoginDialog('机器人用户名*'), findsOneWidget);
    expect(inTelegramLoginDialog('允许登录域名*'), findsOneWidget);
    expect(inTelegramLoginDialog('授权回调地址'), findsOneWidget);
    expect(inTelegramLoginDialog('保存配置'), findsOneWidget);
    expect(inTelegramLoginDialog('启用 Telegram 授权登录'), findsNothing);

    await tester.tap(find.byTooltip('返回'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const ValueKey('identity-auth-tab-enterprise')),
    );
    await tester.pumpAndSettle();
    expect(find.text('企业身份源 / SSO'), findsWidgets);
    expect(find.text('OIDC'), findsOneWidget);
    expect(find.text('SAML 2.0'), findsOneWidget);
    expect(find.text('LDAP / Active Directory'), findsOneWidget);
    expect(find.text('FerrisKey'), findsWidgets);
    expect(find.text('ghcr.io/ferriskey/ferriskey'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('integration-provider-configure-FerrisKey')),
    );
    await tester.pumpAndSettle();

    dialog = find.byType(SettingsContentPanel);
    Finder inFerrisKeyDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inFerrisKeyDialog('FerrisKey 配置'), findsOneWidget);
    expect(inFerrisKeyDialog('服务地址（SERVER_PUBLIC_URL）'), findsOneWidget);
    expect(inFerrisKeyDialog('Realm'), findsOneWidget);
    expect(inFerrisKeyDialog('Issuer / Authority'), findsOneWidget);
    expect(inFerrisKeyDialog('Discovery Endpoint'), findsOneWidget);
    expect(inFerrisKeyDialog('Client ID'), findsOneWidget);
    expect(inFerrisKeyDialog('Client Secret'), findsOneWidget);
    expect(inFerrisKeyDialog('Redirect URI'), findsOneWidget);
    expect(inFerrisKeyDialog('Scopes'), findsOneWidget);
    expect(inFerrisKeyDialog('Require PKCE（S256）'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ferriskey-protocol')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAML 2.0').last);
    await tester.pumpAndSettle();

    expect(inFerrisKeyDialog('IdP Entity ID'), findsOneWidget);
    expect(inFerrisKeyDialog('IdP Metadata URL'), findsOneWidget);
    expect(inFerrisKeyDialog('SP Entity ID'), findsOneWidget);
    expect(inFerrisKeyDialog('ACS URL'), findsOneWidget);
    expect(inFerrisKeyDialog('Name ID Format'), findsOneWidget);
    expect(inFerrisKeyDialog('Want AuthnRequests Signed'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, '保存配置'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-通用 展示业务页', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('通用').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('基础信息'), findsOneWidget);
    expect(find.text('站点名称'), findsOneWidget);
    expect(find.text('网站URL'), findsOneWidget);
    expect(find.text('Favorites Icon'), findsOneWidget);
    expect(find.text('备案信息'), findsOneWidget);

    await scrollContent(tester);
    expect(find.text('保存修改'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-本地化 展示业务页', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('本地化').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('语言与地区'), findsOneWidget);
    expect(find.text('默认语言'), findsOneWidget);

    await scrollContent(tester);
    expect(find.text('货币单位'), findsOneWidget);
    expect(find.text('数字分离器'), findsOneWidget);

    await scrollContent(tester);
    expect(find.text('日期样式'), findsOneWidget);

    await scrollContent(tester);
    expect(find.text('保存修改'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-电子邮件 支持多个 SMTP 配置并通过新增子视图保存', (tester) async {
    await openDialog(tester);

    await openChannelPage(tester, '电子邮件');

    expect(inContent(tester, '电子邮件'), isTrue);
    expect(find.text('配置多个 SMTP 邮件服务商与发件人。'), findsOneWidget);
    expect(find.text('新增'), findsOneWidget);
    expect(find.text('CIAM'), findsOneWidget);
    expect(find.text('Marketing'), findsOneWidget);
    expect(find.textContaining('smtp.yourservice.com:587'), findsOneWidget);
    expect(find.textContaining('smtp.marketing.com:465'), findsOneWidget);

    await tester.tap(find.text('新增'));
    await tester.pumpAndSettle();

    expect(find.text('新增电子邮件'), findsOneWidget);
    expect(find.text('SMTP 服务器与发件人配置。'), findsOneWidget);
    expect(find.text('SMTP 服务器'), findsOneWidget);
    expect(find.text('SMTP地址'), findsOneWidget);
    expect(find.text('SMTP安全'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'SMTP地址'),
      'smtp.support.com',
    );

    await scrollContent(tester, times: 2);
    expect(find.text('发送测试邮件'), findsNWidgets(2));
    await tester.tap(find.text('保存修改'));
    await tester.pumpAndSettle();

    expect(find.text('新增电子邮件'), findsNothing);
    expect(find.text('未命名邮箱配置'), findsOneWidget);
    expect(find.textContaining('smtp.support.com:587'), findsOneWidget);
    final settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(settingButtons, findsNWidgets(3));

    await tester.tap(settingButtons.first);
    await tester.pumpAndSettle();
    expect(find.text('编辑电子邮件'), findsOneWidget);
    final smtpField = tester.widget<TextField>(
      find.widgetWithText(TextField, 'SMTP地址'),
    );
    expect(smtpField.controller?.text, 'smtp.yourservice.com');

    await tester.tap(find.text('返回'));
    await tester.pumpAndSettle();
    expect(find.text('新增'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-编码规则 展示业务页并可编辑规则', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('编码规则').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('系统所有单号生成规则，以及单号前缀。'), findsOneWidget);
    expect(find.text('销售单号'), findsOneWidget);
    // 表格占满内容区宽度（内容区 1300px - 两侧内边距）
    expect(tester.getSize(find.byType(Card).first).width, greaterThan(1200));

    // 打开第一条规则的编辑面板
    await tester.tap(find.text('编辑').hitTestable().first);
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    expect(
      find.descendant(of: dialog, matching: find.text('名称')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('单号前缀')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('生成单号规则')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('保存生效')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('取消')),
      findsOneWidget,
    );
    // 关闭面板后滚动到底部行
    await tester.tap(
      find.descendant(of: dialog, matching: find.byTooltip('返回')),
    );
    await tester.pumpAndSettle();
    await scrollContent(tester);
    expect(find.text('批次号'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });
}
