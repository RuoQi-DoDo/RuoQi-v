/// SMTP 安全方式。
enum EmailSecurity {
  none('None'),
  ssl('SSL'),
  tls('TLS'),
  starttls('STARTTLS');

  const EmailSecurity(this.label);

  final String label;
}

/// 单个电子邮件服务商配置。
class EmailServerConfig {
  const EmailServerConfig({
    required this.id,
    required this.smtpAddress,
    required this.smtpPort,
    required this.security,
    required this.username,
    required this.password,
    required this.senderName,
    required this.senderAddress,
    required this.replyAddress,
  });

  final String id;
  final String smtpAddress;
  final String smtpPort;
  final EmailSecurity security;
  final String username;
  final String password;
  final String senderName;
  final String senderAddress;
  final String replyAddress;

  String get displayName =>
      senderName.trim().isNotEmpty ? senderName.trim() : '未命名邮箱配置';
}

const defaultEmailServerConfigs = [
  EmailServerConfig(
    id: 'default',
    smtpAddress: 'smtp.yourservice.com',
    smtpPort: '587',
    security: EmailSecurity.none,
    username: 'nicetoseeyou',
    password: 'password',
    senderName: 'CIAM',
    senderAddress: 'email@yourcompany.com',
    replyAddress: 'email-replies@yourcompany.com',
  ),
  EmailServerConfig(
    id: 'marketing',
    smtpAddress: 'smtp.marketing.com',
    smtpPort: '465',
    security: EmailSecurity.ssl,
    username: 'marketing',
    password: 'password',
    senderName: 'Marketing',
    senderAddress: 'marketing@yourcompany.com',
    replyAddress: 'marketing-replies@yourcompany.com',
  ),
];
