import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _domains = [
  RuoQiDataSourceDomain(id: 'system', label: '系统管理'),
  RuoQiDataSourceDomain(id: 'wms', label: 'WMS 管理'),
];

void main() {
  test('数据源选择支持全局默认和分域覆盖', () {
    const selection = RuoQiDataSourceSelection(
      defaultMode: RuoQiDataSourceMode.mock,
      overrides: {'wms': RuoQiDataSourceMode.apiTest},
    );

    expect(selection.modeFor('system'), RuoQiDataSourceMode.mock);
    expect(selection.modeFor('wms'), RuoQiDataSourceMode.apiTest);
    expect(selection.statusFor(_domains), RuoQiDataSourceStatus.mixed);
    expect(selection.signature, 'mock(wms=apiTest)');
  });

  test('数据源环境参数兼容 prototype 和 real 别名', () {
    expect(
      RuoQiDataSourceSelection.parseMode('prototype'),
      RuoQiDataSourceMode.mock,
    );
    expect(
      RuoQiDataSourceSelection.parseMode('real'),
      RuoQiDataSourceMode.apiTest,
    );
    expect(
      RuoQiDataSourceSelection.parseMode('dev'),
      RuoQiDataSourceMode.apiDevelopment,
    );
    expect(
      RuoQiDataSourceSelection.parseMode('local'),
      RuoQiDataSourceMode.apiDevelopment,
    );
    expect(
      RuoQiDataSourceSelection.parseMode('development'),
      RuoQiDataSourceMode.apiDevelopment,
    );
    expect(
      RuoQiDataSourceSelection.parseMode('production'),
      RuoQiDataSourceMode.apiProduction,
    );
    expect(RuoQiDataSourceSelection.parseMode('unknown'), isNull);
  });

  testWidgets('右上角按钮可以打开面板并应用开发环境', (tester) async {
    RuoQiDataSourceSelection? changed;
    await tester.pumpWidget(
      RuoQiDataSourceScope(
        selection: const RuoQiDataSourceSelection(),
        domains: _domains,
        showSwitcher: true,
        onChanged: (value) => changed = value,
        child: const MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topRight,
              child: RuoQiDataSourceDevButton(),
            ),
          ),
        ),
      ),
    );

    expect(find.text('原型'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('data-source-dev-button')));
    await tester.pumpAndSettle();

    expect(find.text('数据源'), findsOneWidget);
    expect(find.text('优先使用原型数据；未提供原型的模块会继续使用测试环境。'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('data-source-global-development')),
      findsOneWidget,
    );

    await tester.tap(find.text('开发环境').first);
    await tester.pumpAndSettle();
    expect(
      find.text('连接本地开发后端（http://127.0.0.1:9009）；未接入 API 的模块会显示待接入提示。'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('data-source-apply')));
    await tester.pumpAndSettle();

    expect(changed?.defaultMode, RuoQiDataSourceMode.apiDevelopment);
  });

  testWidgets('未接入 API 的业务域展示明确待接入页', (tester) async {
    await tester.pumpWidget(
      const RuoQiDataSourceScope(
        selection: RuoQiDataSourceSelection(
          defaultMode: RuoQiDataSourceMode.apiTest,
        ),
        domains: _domains,
        showSwitcher: true,
        child: MaterialApp(
          home: RuoQiDataSourceGate(domainId: 'system', child: Text('原型系统页面')),
        ),
      ),
    );

    expect(find.text('原型系统页面'), findsNothing);
    expect(find.text('系统管理的真实 API 尚未接入'), findsOneWidget);
  });

  testWidgets('只有真实 API 的业务域在原型模式下不会静默展示假数据', (tester) async {
    const apiOnlyDomains = [
      RuoQiDataSourceDomain(
        id: 'tospino',
        label: 'Tospino',
        mockAvailable: false,
        apiAvailable: true,
      ),
    ];
    await tester.pumpWidget(
      const RuoQiDataSourceScope(
        selection: RuoQiDataSourceSelection(),
        domains: apiOnlyDomains,
        showSwitcher: true,
        child: MaterialApp(
          home: RuoQiDataSourceGate(
            domainId: 'tospino',
            child: Text('Tospino 真实页面'),
          ),
        ),
      ),
    );

    expect(find.text('Tospino 真实页面'), findsNothing);
    expect(find.text('Tospino的原型数据尚未接入'), findsOneWidget);
  });
}
