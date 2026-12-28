import 'package:ruoqi_platform_pc/system/channels_module/email_settings_page/email_models.dart';

/// 验证消息的高层发送渠道分组。
enum VerificationChannelGroup { email, sms, ott }

/// 验证消息设置项。
class VerificationMessageItem {
  const VerificationMessageItem({
    required this.name,
    required this.description,
    required this.subject,
    required this.sender,
    required this.sceneVariables,
    required this.channels,
    this.isCommon = false,
    this.inheritCommon = false,
  });

  final String name;
  final String description;

  /// 主题（邀请用户为「我们邀请您加入 ${Site Name}」）。
  final String subject;

  /// 发件人。
  final String sender;

  /// 场景变量说明，如「用户账号：\${user_account}」。
  final List<String> sceneVariables;

  /// 当前场景启用的模板渠道配置。
  final List<VerificationChannelConfig> channels;

  /// 是否为「通用验证」默认配置。
  final bool isCommon;

  /// 是否继承「通用验证」的渠道、模板与优先级配置。
  final bool inheritCommon;

  T? channel<T extends VerificationChannelConfig>() {
    for (final config in channels) {
      if (config is T) {
        return config;
      }
    }
    return null;
  }
}

/// 验证消息模板渠道基类。
sealed class VerificationChannelConfig {
  const VerificationChannelConfig({required this.enabled});

  final bool enabled;
}

/// 电子邮件模板配置。
final class VerificationEmailChannel extends VerificationChannelConfig {
  const VerificationEmailChannel({
    required this.body,
    this.channelId = 'default',
    super.enabled = false,
  });

  final String body;

  /// 选择的已配置电子邮件渠道 ID。
  final String channelId;
}

/// 短信模板配置：腾讯云 / 阿里云 / Arkesel。
enum VerificationSmsProvider { tencent, aliyun, arkesel }

const _defaultSmsProviderEnabled = <VerificationSmsProvider, bool>{
  VerificationSmsProvider.tencent: false,
  VerificationSmsProvider.aliyun: true,
  VerificationSmsProvider.arkesel: false,
};

const _defaultSmsProviderPriorities = <VerificationSmsProvider, int>{
  VerificationSmsProvider.tencent: 2,
  VerificationSmsProvider.aliyun: 1,
  VerificationSmsProvider.arkesel: 3,
};

final class VerificationSmsChannel extends VerificationChannelConfig {
  const VerificationSmsChannel({
    required this.tencentTemplateId,
    required this.aliyunTemplateId,
    required this.body,
    this.providerEnabled = _defaultSmsProviderEnabled,
    this.providerPriorities = _defaultSmsProviderPriorities,
    super.enabled = false,
  });

  final String tencentTemplateId;
  final String aliyunTemplateId;

  /// Arkesel 直接编写的短信内容。
  final String body;

  /// 各短信服务商是否启用。
  final Map<VerificationSmsProvider, bool> providerEnabled;

  /// 短信发送优先级与失败切换顺序，数字越小越先发送。
  final Map<VerificationSmsProvider, int> providerPriorities;
}

/// WhatsApp 模板引用配置。
final class VerificationWhatsappChannel extends VerificationChannelConfig {
  const VerificationWhatsappChannel({
    required this.templateName,
    required this.languageCode,
    super.enabled = false,
  });

  final String templateName;
  final String languageCode;
}

/// Telegram 文本模板配置。
final class VerificationTelegramChannel extends VerificationChannelConfig {
  const VerificationTelegramChannel({
    required this.body,
    super.enabled = false,
  });

  final String body;
}

const _emailBody =
    'Your \${Site Name} verification code is \${verification code} , '
    'Valid within 15 minutes. Please do disclose to anyobne.\n'
    'Identification code: \${Identification code}. \n';

const _smsBody =
    '\${Site Name} Verification code:  \${verification code} '
    'from \${Site Name},valid for 15 minutes.Please do not disclose it to '
    'anyone.\nIdentification code: \${Identification code}';

const _inviteEmailBody =
    '\${user_nick} wants to join them on \${Site Name}\n'
    'Identification code: \${Identification code}. \n';

const _inviteSmsBody =
    '\${user_nick} wants to join them on \${Site Name}. '
    'Invite link: \${Invite Link}';

const _userAccountVar = '用户账号：\${user_account}';

String verificationEmailChannelDisplayName(String channelId) {
  for (final config in defaultEmailServerConfigs) {
    if (config.id == channelId) {
      return config.displayName;
    }
  }
  return '未命名邮箱配置';
}

/// 验证消息设置项列表（对应 设置-验证消息 原型）。
const verificationMessageItems = [
  VerificationMessageItem(
    name: '通用验证',
    description: '未单独配置的验证场景默认使用此模板与发送渠道。',
    subject: '',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [_userAccountVar],
    isCommon: true,
    channels: [
      VerificationEmailChannel(body: _emailBody, enabled: true),
      VerificationSmsChannel(
        tencentTemplateId: '',
        aliyunTemplateId: '326565',
        body: _smsBody,
        enabled: true,
      ),
      VerificationWhatsappChannel(
        templateName: 'verify_copycode_v20250726',
        languageCode: 'en',
      ),
      VerificationTelegramChannel(body: _smsBody),
    ],
  ),
  VerificationMessageItem(
    name: '验证码登录',
    description: '用户使用验证码登录时，发送的通知消息',
    subject: '',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [_userAccountVar],
    inheritCommon: true,
    channels: [
      VerificationEmailChannel(body: _emailBody, enabled: true),
      VerificationSmsChannel(
        tencentTemplateId: '',
        aliyunTemplateId: '326565',
        body: _smsBody,
        enabled: true,
      ),
      VerificationWhatsappChannel(
        templateName: 'verify_copycode_v20250726',
        languageCode: 'en',
      ),
      VerificationTelegramChannel(body: _smsBody),
    ],
  ),
  VerificationMessageItem(
    name: '注册验证',
    description: '用户注册验证时，发送的通知消息',
    subject: '',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [_userAccountVar],
    inheritCommon: true,
    channels: [
      VerificationEmailChannel(body: _emailBody, enabled: true),
      VerificationSmsChannel(
        tencentTemplateId: '2566',
        aliyunTemplateId: '326565',
        body: _smsBody,
        enabled: true,
      ),
      VerificationWhatsappChannel(
        templateName: 'verify_copycode_v20250726',
        languageCode: 'en',
      ),
      VerificationTelegramChannel(body: _smsBody),
    ],
  ),
  VerificationMessageItem(
    name: '修改密码验证',
    description: '用户修改密码时，发送的通知消息',
    subject: '',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [_userAccountVar],
    inheritCommon: true,
    channels: [
      VerificationEmailChannel(body: _emailBody, enabled: true),
      VerificationSmsChannel(
        tencentTemplateId: '2566',
        aliyunTemplateId: '326565',
        body: _smsBody,
        enabled: true,
      ),
      VerificationWhatsappChannel(
        templateName: 'verify_copycode_v20250726',
        languageCode: 'en',
      ),
      VerificationTelegramChannel(body: _smsBody),
    ],
  ),
  VerificationMessageItem(
    name: '密码重置验证',
    description: '用户重置密码时，发送的通知消息',
    subject: '',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [_userAccountVar],
    inheritCommon: true,
    channels: [
      VerificationEmailChannel(body: _emailBody, enabled: true),
      VerificationSmsChannel(
        tencentTemplateId: '2566',
        aliyunTemplateId: '326565',
        body: _smsBody,
        enabled: true,
      ),
      VerificationWhatsappChannel(
        templateName: 'verify_copycode_v20250726',
        languageCode: 'en',
      ),
      VerificationTelegramChannel(body: _smsBody),
    ],
  ),
  VerificationMessageItem(
    name: '邀请用户',
    description: '邀请用户时，发送的通知消息',
    subject: '我们邀请您加入 \${Site Name}',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [
      _userAccountVar,
      '用户昵称：\${user_nick}',
      '网站名称：\${Site Name}',
      '邀请链接：\${Invite Link}',
    ],
    channels: [
      VerificationEmailChannel(body: _inviteEmailBody, enabled: true),
      VerificationSmsChannel(
        tencentTemplateId: '',
        aliyunTemplateId: '',
        body: _inviteSmsBody,
      ),
      VerificationWhatsappChannel(templateName: '', languageCode: 'en'),
      VerificationTelegramChannel(body: _inviteSmsBody),
    ],
  ),
];

VerificationMessageItem get commonVerificationMessage {
  return verificationMessageItems.firstWhere((item) => item.isCommon);
}

List<String> verificationChannelLabels(VerificationMessageItem item) {
  final source = item.inheritCommon
      ? commonVerificationMessage.channels
      : item.channels;
  final labels = <String>[];
  for (final config in source) {
    if (!config.enabled) {
      continue;
    }
    switch (config) {
      case VerificationEmailChannel():
        labels.add(
          '电子邮件 · ${verificationEmailChannelDisplayName(config.channelId)}',
        );
      case VerificationSmsChannel():
        final providers =
            VerificationSmsProvider.values
                .where((provider) => config.providerEnabled[provider] ?? false)
                .toList()
              ..sort(
                (a, b) => (config.providerPriorities[a] ?? a.index + 1)
                    .compareTo(config.providerPriorities[b] ?? b.index + 1),
              );
        for (final provider in providers) {
          final priority =
              config.providerPriorities[provider] ?? provider.index + 1;
          labels.add(
            '短信 · ${verificationSmsProviderLabel(provider)} · P$priority',
          );
        }
      case VerificationWhatsappChannel():
        labels.add('OTT · WhatsApp');
      case VerificationTelegramChannel():
        labels.add('OTT · Telegram');
    }
  }
  return labels;
}

String verificationSmsProviderLabel(VerificationSmsProvider provider) {
  return switch (provider) {
    VerificationSmsProvider.tencent => '腾讯云',
    VerificationSmsProvider.aliyun => '阿里云',
    VerificationSmsProvider.arkesel => 'Arkesel',
  };
}
