import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class OcrChannelBody extends StatelessWidget {
  const OcrChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: 'OCR渠道',
    description: '识别证照、面单、发票和图片文字。',
    info: 'OCR 渠道用于将图片和扫描件转换为结构化数据，可服务于资质审核、运单识别、发票录入等场景。',
    icon: Icons.document_scanner_outlined,
    providers: [
      ChannelProviderItem(
        name: 'Google Cloud Vision',
        description: '通用文字识别与文档结构化。',
        endpoint: 'vision.googleapis.com',
      ),
      ChannelProviderItem(
        name: 'Azure AI Vision',
        description: '文档、发票和手写文字识别。',
        endpoint: 'api.cognitive.microsoft.com',
      ),
      ChannelProviderItem(
        name: '阿里云 OCR',
        description: '证照、票据和通用文字识别。',
        endpoint: 'ocr-api.cn-hangzhou.aliyuncs.com',
      ),
      ChannelProviderItem(
        name: 'Tesseract',
        description: '本地化多语言 OCR 引擎。',
        endpoint: 'internal/tesseract',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
