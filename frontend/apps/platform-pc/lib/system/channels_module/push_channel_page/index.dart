import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class PushChannelBody extends StatelessWidget {
  const PushChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '推送渠道',
    description: '配置 App Push 与 Web Push 等实时消息推送服务商。',
    info: '推送渠道用于向移动端或浏览器发送实时通知，是邮件、短信和 OTT 之外的独立触达能力。',
    icon: Icons.notifications_active_outlined,
    providers: [
      ChannelProviderItem(
        name: 'Firebase Cloud Messaging',
        description: 'Android、Web 等平台的统一消息推送。',
        endpoint: 'fcm.googleapis.com',
      ),
      ChannelProviderItem(
        name: 'Apple Push Notification service',
        description: 'iOS、macOS 远程通知服务。',
        endpoint: 'api.push.apple.com',
      ),
      ChannelProviderItem(
        name: '华为推送',
        description: 'HarmonyOS 与 Android 厂商推送通道。',
        endpoint: 'push-api.cloud.huawei.com',
      ),
      ChannelProviderItem(
        name: '小米推送',
        description: 'Android 厂商消息推送通道。',
        endpoint: 'api.xmpush.xiaomi.com',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
