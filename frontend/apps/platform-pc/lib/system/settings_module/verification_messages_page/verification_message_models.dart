/// 验证消息设置项。
class VerificationMessageItem {
  const VerificationMessageItem({
    required this.name,
    required this.description,
    required this.subject,
    required this.sender,
    required this.sceneVariables,
    required this.channels,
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
  const VerificationEmailChannel({required this.body, super.enabled = false});

  final String body;
}

/// 短信模板配置：腾讯云 / 阿里云 / Arkesel。
final class VerificationSmsChannel extends VerificationChannelConfig {
  const VerificationSmsChannel({
    required this.tencentTemplateId,
    required this.aliyunTemplateId,
    required this.body,
    super.enabled = false,
  });

  final String tencentTemplateId;
  final String aliyunTemplateId;

  /// Arkesel 直接编写的短信内容。
  final String body;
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

/// 验证消息设置项列表（对应 设置-验证消息 原型）。
const verificationMessageItems = [
  VerificationMessageItem(
    name: '验证码登录',
    description: '用户使用验证码登录时，发送的通知消息',
    subject: '',
    sender: 'Avey<avey777@163.com>',
    sceneVariables: [_userAccountVar],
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
