import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'email_models.dart';
import 'email_settings_subview.dart';

/// 设置-电子邮件 业务正文。
///
/// 支持配置多个 SMTP 邮件服务商；列表卡片沿用短信服务商卡片风格，
/// 点击「新增」或卡片「设置」进入表单子视图。
class EmailSettingsBody extends StatefulWidget {
  const EmailSettingsBody({super.key});

  @override
  State<EmailSettingsBody> createState() => _EmailSettingsBodyState();
}

class _EmailSettingsBodyState extends State<EmailSettingsBody> {
  final List<EmailServerConfig> _configs = [
    const EmailServerConfig(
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
  ];

  bool _showForm = false;
  EmailServerConfig? _editingConfig;
  int _nextId = 2;

  void _startAdd() {
    setState(() {
      _editingConfig = null;
      _showForm = true;
    });
  }

  void _startEdit(EmailServerConfig config) {
    setState(() {
      _editingConfig = config;
      _showForm = true;
    });
  }

  void _cancelForm() {
    setState(() {
      _showForm = false;
      _editingConfig = null;
    });
  }

  void _saveConfig(EmailServerConfig config) {
    setState(() {
      if (_editingConfig == null) {
        _configs.add(
          EmailServerConfig(
            id: 'email-${_nextId++}',
            smtpAddress: config.smtpAddress,
            smtpPort: config.smtpPort,
            security: config.security,
            username: config.username,
            password: config.password,
            senderName: config.senderName,
            senderAddress: config.senderAddress,
            replyAddress: config.replyAddress,
          ),
        );
      } else {
        final index = _configs.indexWhere(
          (item) => item.id == _editingConfig!.id,
        );
        if (index >= 0) {
          _configs[index] = config;
        }
      }
      _showForm = false;
      _editingConfig = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showForm) {
      return EmailSettingsSubview(
        initialConfig: _editingConfig,
        onSave: _saveConfig,
        onCancel: _cancelForm,
      );
    }

    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '电子邮件',
                    style: zh(
                      theme.textTheme.headlineSmall!.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.xxs),
                  Text(
                    '配置多个 SMTP 邮件服务商与发件人。',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.md),
            FilledButton.icon(
              onPressed: _startAdd,
              style: RuQiButtonStyles.primary(context),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('新增'),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.lg),
        for (final (index, config) in _configs.indexed) ...[
          _EmailProviderCard(
            config: config,
            onSetting: () => _startEdit(config),
          ),
          if (index < _configs.length - 1)
            const SizedBox(height: RuQiSpacing.md),
        ],
      ],
    );
  }
}

class _EmailProviderCard extends StatelessWidget {
  const _EmailProviderCard({required this.config, required this.onSetting});

  final EmailServerConfig config;
  final VoidCallback onSetting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final smtp = config.smtpAddress.trim().isEmpty
        ? '未配置 SMTP'
        : 'SMTP：${config.smtpAddress}:${config.smtpPort}';
    final sender = config.senderAddress.trim().isEmpty
        ? '未配置发件地址'
        : '发件地址：${config.senderAddress}';
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.mail_outline_rounded,
                size: 22,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: RuQiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config.displayName,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$smtp · $sender',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '安全方式：${config.security.label}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            TextButton(
              onPressed: onSetting,
              style: RuQiButtonStyles.link(context),
              child: const Text('设置'),
            ),
          ],
        ),
      ),
    );
  }
}
