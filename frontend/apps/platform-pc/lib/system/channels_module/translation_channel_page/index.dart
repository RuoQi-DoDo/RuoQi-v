import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class TranslationChannelBody extends StatelessWidget {
  const TranslationChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: '翻译渠道',
    description: '配置多语言内容自动翻译服务。',
    info: '翻译渠道用于商品、页面、模板和客服内容的多语言翻译，支持术语表、语言检测和批量任务。',
    icon: Icons.translate_rounded,
    providers: [
      ChannelProviderItem(
        name: 'Google Translate',
        description: '多语言文本翻译与语言检测。',
        endpoint: 'translation.googleapis.com',
      ),
      ChannelProviderItem(
        name: 'DeepL',
        description: '高质量文本与文档翻译。',
        endpoint: 'api-free.deepl.com',
      ),
      ChannelProviderItem(
        name: 'Azure Translator',
        description: '企业级文本翻译与术语管理。',
        endpoint: 'api.cognitive.microsofttranslator.com',
      ),
      ChannelProviderItem(
        name: 'Amazon Translate',
        description: '批量内容与实时文本翻译。',
        endpoint: 'translate.us-east-1.amazonaws.com',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
