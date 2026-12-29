import 'package:common/common.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ruoqi_app_miniapp/app_shell.dart';
import 'package:ruoqi_app_miniapp/bootstrap/data_source.dart';
import 'package:ruoqi_app_miniapp/main.dart';
import 'package:ruoqi_app_miniapp/miniapp/hr/hr_miniapp.dart';
import 'package:ruoqi_app_miniapp/miniapp/hr/hr_models.dart';
import 'package:ruoqi_app_miniapp/miniapp/hr/hr_mock_data.dart';
import 'package:ruoqi_app_miniapp/miniapp/hr/hr_repository.dart';
import 'package:ruoqi_app_miniapp/miniapp/tospino/api/tospino_api.dart';
import 'package:ruoqi_app_miniapp/miniapp/tospino/tospino_miniapp.dart';
import 'package:ruoqi_app_miniapp/pages/profile/me_page.dart';
import 'package:ruoqi_app_miniapp/pages/settings/data_source_page.dart';

class _TrackingHrRepository implements HrRepository {
  int loadCount = 0;

  @override
  Future<HrSeedData> loadSnapshot() async {
    loadCount++;
    return HrMockData.seed();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('默认保留 Tospino 的测试环境，其余域使用原型', () {
    final selection = appMiniProgramDataSourceFromEnvironment();

    expect(
      selection.modeFor(AppMiniProgramDataDomain.customer.id),
      RuoQiDataSourceMode.mock,
    );
    expect(
      selection.modeFor(AppMiniProgramDataDomain.tospino.id),
      RuoQiDataSourceMode.apiTest,
    );
    expect(
      selection.modeFor(AppMiniProgramDataDomain.hr.id),
      RuoQiDataSourceMode.mock,
    );
  });

  test('开发环境使用本地后端默认地址', () {
    expect(
      TospinoConfig.apiBaseUrlFor(RuoQiDataSourceMode.apiDevelopment),
      'http://127.0.0.1:9009',
    );
    expect(
      TospinoConfig.ssoBaseUrlFor(RuoQiDataSourceMode.apiDevelopment),
      'http://127.0.0.1:9009',
    );
    expect(
      HrConfig.apiBaseUrlFor(RuoQiDataSourceMode.apiDevelopment),
      'http://127.0.0.1:9009',
    );
  });

  testWidgets('数据源入口位于我的页面，切到测试环境后其他页面显示待接入', (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BusinessApp(initiallyAuthenticated: true));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('data-source-dev-button')), findsNothing);
    await tester.tap(find.byKey(const Key('host-tab-me')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('me-data-source')), findsOneWidget);
    expect(find.text('原型'), findsOneWidget);
    await tester.tap(find.byKey(const Key('me-data-source')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('data-source-page')), findsOneWidget);
    expect(
      find.byKey(const Key('data-source-option-production')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('data-source-option-test')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-page-apply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('me-page')), findsOneWidget);
    expect(find.text('测试环境'), findsOneWidget);
    await tester.tap(find.byKey(const Key('host-tab-home')));
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('data-source-api-pending-customer')),
      findsOneWidget,
    );
    expect(find.text('客户业务的真实 API 尚未接入'), findsOneWidget);

    await tester.tap(find.byKey(const Key('host-tab-me')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('me-data-source')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-option-mock')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-page-apply')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('host-tab-home')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('customer-home-scroll')), findsOneWidget);
  });

  testWidgets('数据源页面可以选择生产环境', (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BusinessApp(initiallyAuthenticated: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('host-tab-me')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('me-data-source')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-option-production')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-page-apply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('me-page')), findsOneWidget);
    expect(find.text('生产环境'), findsOneWidget);
  });

  testWidgets('数据源页面可以选择开发环境', (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const BusinessApp(initiallyAuthenticated: true));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('host-tab-me')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('me-data-source')));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('data-source-option-development')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('data-source-option-development')));
    await tester.pumpAndSettle();
    expect(
      find.text('连接本地开发后端（http://127.0.0.1:9009）；未接入 API 的模块会显示待接入提示。'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('data-source-page-apply')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('me-page')), findsOneWidget);
    expect(find.text('开发环境'), findsOneWidget);
  });

  testWidgets('关闭开发入口后我的页面不显示数据源', (tester) async {
    await tester.pumpWidget(
      BusinessAppFrame(
        title: 'hidden switch test',
        enableDataSourceSwitcher: false,
        home: (_) => const MePage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('me-data-source')), findsNothing);
  });

  testWidgets('HR 跟随全局数据源切换 mock 与远程仓库', (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final remoteRepository = _TrackingHrRepository();

    await tester.pumpWidget(
      BusinessAppFrame(
        title: 'HR switch test',
        initialDataSource: const RuoQiDataSourceSelection(),
        enableDataSourceSwitcher: true,
        home: (_) => HrMiniProgram(remoteRepository: remoteRepository),
      ),
    );
    await tester.pumpAndSettle();

    expect(remoteRepository.loadCount, 0);
    expect(find.text('林知夏'), findsOneWidget);

    Navigator.of(tester.element(find.byType(HrMiniProgram)))
        .push<void>(DataSourcePage.route());
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-option-test')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('data-source-page-apply')));
    await tester.pumpAndSettle();

    expect(remoteRepository.loadCount, 1);
  });

  testWidgets('Tospino 未提供原型数据时展示明确待接入页', (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RuoQiDataSourceScope(
        selection: const RuoQiDataSourceSelection(),
        domains: appMiniProgramDataSourceDomains,
        showSwitcher: true,
        onChanged: (_) {},
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).push(TospinoMiniProgram.route()),
                  child: const Text('打开 Tospino'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开 Tospino'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('data-source-mock-pending-tospino')),
      findsOneWidget,
    );
    expect(find.text('Tospino的原型数据尚未接入'), findsOneWidget);
  });

  testWidgets('Tospino 生产环境未配置时不会静默连接测试环境', (tester) async {
    tester.view.physicalSize = const Size(414, 896);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      RuoQiDataSourceScope(
        selection: const RuoQiDataSourceSelection(
          defaultMode: RuoQiDataSourceMode.apiProduction,
        ),
        domains: appMiniProgramDataSourceDomains,
        showSwitcher: true,
        onChanged: (_) {},
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.of(context).push(TospinoMiniProgram.route()),
                  child: const Text('打开 Tospino'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('打开 Tospino'));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const Key('tospino-production-config-missing')),
      findsOneWidget,
    );
    expect(find.text('生产环境尚未配置'), findsOneWidget);
  });
}
