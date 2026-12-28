import 'package:flutter_test/flutter_test.dart';
import 'package:ruoqi_platform_pc/system/basic_module/rate_history_page/exchange_rate_channel_models.dart';
import 'package:ruoqi_platform_pc/system/shared/exchange_rate_channel_controller.dart';

void main() {
  test('原型汇率目录提供多个渠道并支持切换', () {
    final controller = ExchangeRateChannelController();

    expect(controller.sources.length, 2);
    expect(controller.source.code, 'xe');
    expect(controller.sources.first.isActive, isTrue);
    expect(controller.sources.last.isActive, isFalse);

    controller.selectChannel('ecb');

    expect(controller.source.code, 'ecb');
    expect(controller.source.name, '欧洲央行参考汇率');
    expect(controller.sources.first.isActive, isFalse);
    expect(controller.sources.last.isActive, isTrue);
  });

  test('在线更新按当前渠道编码回调并更新渠道状态', () async {
    String? requestedSourceCode;
    final controller = ExchangeRateChannelController(
      sources: const [ecbExchangeRateChannel],
      onSync: (sourceCode) async {
        requestedSourceCode = sourceCode;
        return ecbExchangeRateChannel.copyWith(
          currentVersion: '2026.12.28',
          latestVersion: '2026.12.28',
          lastSyncedAt: '2026-12-28 10:00:00',
          lastCheckedAt: '2026-12-28 10:00:00',
          isActive: true,
        );
      },
    );

    final result = await controller.syncChannel('ecb');

    expect(requestedSourceCode, 'ecb');
    expect(result.updated, isTrue);
    expect(result.version, '2026.12.28');
    expect(controller.source.currentVersion, '2026.12.28');
    expect(controller.syncing, isFalse);
  });
}
