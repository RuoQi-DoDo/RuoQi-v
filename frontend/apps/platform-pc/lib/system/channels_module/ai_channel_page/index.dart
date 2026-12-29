import 'package:material_ui/material_ui.dart';

import '../integration_channel_page/index.dart';

class AiChannelBody extends StatelessWidget {
  const AiChannelBody({super.key});

  static const _config = IntegrationChannelConfig(
    title: 'AI渠道',
    description: '配置大模型、生成式 AI 与智能分析服务。',
    info: 'AI 渠道集中维护大模型服务商，供内容生成、分类抽取、智能客服和业务分析等能力复用。',
    icon: Icons.auto_awesome_outlined,
    providers: [
      ChannelProviderItem(
        name: 'OpenAI',
        description: '通用大模型与工具调用能力。',
        endpoint: 'api.openai.com/v1',
      ),
      ChannelProviderItem(
        name: 'Azure OpenAI',
        description: '企业私有部署与合规大模型服务。',
        endpoint: 'openai.azure.com',
      ),
      ChannelProviderItem(
        name: 'Anthropic',
        description: '长文本理解与生成式 AI 服务。',
        endpoint: 'api.anthropic.com/v1',
      ),
      ChannelProviderItem(
        name: 'DeepSeek',
        description: '中文与通用大模型服务。',
        endpoint: 'api.deepseek.com/v1',
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return const IntegrationChannelBody(config: _config);
  }
}
