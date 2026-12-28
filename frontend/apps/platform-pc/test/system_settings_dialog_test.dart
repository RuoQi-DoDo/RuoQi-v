import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/system/system_settings_dialog.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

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

  testWidgets('仅菜单板块左侧展示平台与业务应用组', (tester) async {
    await openDialog(tester);

    // 顶部导航（样式还原自 管理后台 原型）
    expect(inTopBar(tester, '管理后台'), isTrue);
    for (final tab in ['设置', '用户', '权限', '菜单', '基础', '语言', '日志']) {
      expect(inTopBar(tester, tab), isTrue, reason: '顶部 Tab 应有 $tab');
    }
    final exit = tester.getRect(
      find.widgetWithIcon(IconButton, Icons.radio_button_checked_rounded),
    );
    expect(exit.top, lessThan(65), reason: '返回工作台图标应位于顶部导航栏');
    // 默认 设置 板块保持普通二级菜单。
    for (final item in [
      '通用',
      '本地化',
      '电子邮件',
      '编码规则',
      '短信',
      '支付',
      'auth登录',
      '验证消息',
    ]) {
      expect(inSidebar(tester, item), isTrue, reason: '设置侧栏应有 $item');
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
    expect(inSidebar(tester, 'auth登录'), isFalse);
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

    // 短信 页的卡片从画布 x=250 开始，旧固定裁切会切掉左边 10px
    await tester.tap(find.text('短信').hitTestable().first);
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
    expect(inSidebar(tester, '历史汇率'), isTrue);
    await tester.tap(find.text('历史汇率').hitTestable().first);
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

  testWidgets('设置-验证消息 展示业务页并可打开设置弹窗', (tester) async {
    await openDialog(tester);

    // 左侧菜单切到 验证消息（业务静态页）
    await tester.tap(find.text('验证消息').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('配置各类验证消息的通知模板与发送渠道。'), findsOneWidget);
    expect(find.text('验证码登录'), findsWidgets);
    expect(find.text('邀请用户'), findsWidgets);

    // 点击第一张卡片的 设置 按钮，打开设置弹窗
    final cardButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    expect(cardButtons, findsNWidgets(5));
    await tester.tap(cardButtons.first);
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    Finder inDialog(String text) =>
        find.descendant(of: dialog, matching: find.text(text));
    expect(inDialog('电子邮件'), findsOneWidget);
    expect(inDialog('短信'), findsOneWidget);
    expect(inDialog('腾讯云短信'), findsOneWidget);
    expect(inDialog('阿里云短信'), findsOneWidget);
    expect(inDialog('Arkesel'), findsOneWidget);
    expect(inDialog('主题'), findsOneWidget);
    expect(inDialog('发件人'), findsOneWidget);
    expect(inDialog('模板 ID'), findsNWidgets(2));
    expect(
      find.descendant(of: dialog, matching: find.textContaining('场景变量：用户账号')),
      findsOneWidget,
    );
    expect(inDialog('保存修改'), findsOneWidget);
    expect(inDialog('取消'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('邀请用户设置弹窗为纯邮件配置', (tester) async {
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
    expect(inDialog('短信'), findsNothing);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('邀请链接：\${Invite Link}'),
      ),
      findsOneWidget,
    );
    expect(inDialog('保存修改'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });

  testWidgets('设置-短信 展示业务页并可打开阿里云配置弹窗', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('短信').hitTestable().first);
    await tester.pumpAndSettle();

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

  testWidgets('设置-支付 展示四类支付渠道并可打开对应配置弹窗', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('支付').hitTestable().first);
    await tester.pumpAndSettle();

    expect(inContent(tester, '支付'), isTrue);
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

    await tester.tap(find.byTooltip('关闭'));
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

    await tester.tap(find.byTooltip('关闭'));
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

    await tester.tap(find.byTooltip('关闭'));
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

  testWidgets('设置-auth登录 展示业务页并可打开 Google 配置弹窗', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('auth登录').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('配置第三方账号登录方式。'), findsOneWidget);
    expect(find.text('Google账号登录'), findsWidgets);

    final settingButtons = find.descendant(
      of: find.byType(Card),
      matching: find.text('设置'),
    );
    await tester.tap(settingButtons.first);
    await tester.pumpAndSettle();

    final dialog = find.byType(SettingsContentPanel);
    expect(
      find.descendant(of: dialog, matching: find.text('客户ID')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('Google 帐户电子邮件地址'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: dialog, matching: find.text('保存并启用')),
      findsOneWidget,
    );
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

  testWidgets('设置-电子邮件 展示业务页', (tester) async {
    await openDialog(tester);

    await tester.tap(find.text('电子邮件').hitTestable().first);
    await tester.pumpAndSettle();

    expect(find.text('SMTP 服务器'), findsOneWidget);
    expect(find.text('SMTP地址'), findsOneWidget);
    expect(find.text('SMTP安全'), findsOneWidget);

    await scrollContent(tester);
    expect(find.text('发件人'), findsWidgets);
    expect(find.text('发送测试邮件'), findsWidgets);
    expect(find.text('保存修改'), findsOneWidget);
    expect(find.text('清除'), findsOneWidget);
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
      find.descendant(of: dialog, matching: find.byTooltip('关闭')),
    );
    await tester.pumpAndSettle();
    await scrollContent(tester);
    expect(find.text('批次号'), findsOneWidget);
    expect(tester.takeException(), isNull);
    tester.view.reset();
  });
}
