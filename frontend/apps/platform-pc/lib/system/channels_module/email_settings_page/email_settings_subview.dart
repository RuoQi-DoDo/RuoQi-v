import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'email_models.dart';

/// 电子邮件新增 / 编辑表单子视图。
class EmailSettingsSubview extends StatefulWidget {
  const EmailSettingsSubview({
    super.key,
    required this.onSave,
    required this.onCancel,
    this.initialConfig,
  });

  final EmailServerConfig? initialConfig;
  final ValueChanged<EmailServerConfig> onSave;
  final VoidCallback onCancel;

  @override
  State<EmailSettingsSubview> createState() => _EmailSettingsSubviewState();
}

class _EmailSettingsSubviewState extends State<EmailSettingsSubview> {
  late EmailSecurity _security;
  late final TextEditingController _smtpAddress;
  late final TextEditingController _smtpPort;
  late final TextEditingController _smtpUsername;
  late final TextEditingController _smtpPassword;
  late final TextEditingController _senderName;
  late final TextEditingController _senderAddress;
  late final TextEditingController _replyAddress;
  late final TextEditingController _testContent;

  @override
  void initState() {
    super.initState();
    final config = widget.initialConfig;
    _security = config?.security ?? EmailSecurity.starttls;
    _smtpAddress = TextEditingController(text: config?.smtpAddress ?? '');
    _smtpPort = TextEditingController(text: config?.smtpPort ?? '587');
    _smtpUsername = TextEditingController(text: config?.username ?? '');
    _smtpPassword = TextEditingController(text: config?.password ?? '');
    _senderName = TextEditingController(text: config?.senderName ?? '');
    _senderAddress = TextEditingController(text: config?.senderAddress ?? '');
    _replyAddress = TextEditingController(text: config?.replyAddress ?? '');
    _testContent = TextEditingController(
      text: 'Your \${Site Name} emails are working — hooray!',
    );
  }

  @override
  void dispose() {
    _smtpAddress.dispose();
    _smtpPort.dispose();
    _smtpUsername.dispose();
    _smtpPassword.dispose();
    _senderName.dispose();
    _senderAddress.dispose();
    _replyAddress.dispose();
    _testContent.dispose();
    super.dispose();
  }

  void _clearForm() {
    _smtpAddress.clear();
    _smtpPort.text = '587';
    _smtpUsername.clear();
    _smtpPassword.clear();
    _senderName.clear();
    _senderAddress.clear();
    _replyAddress.clear();
    _testContent.text = 'Your \${Site Name} emails are working — hooray!';
    setState(() => _security = EmailSecurity.starttls);
  }

  void _save() {
    final current = widget.initialConfig;
    widget.onSave(
      EmailServerConfig(
        id: current?.id ?? '',
        smtpAddress: _smtpAddress.text.trim(),
        smtpPort: _smtpPort.text.trim(),
        security: _security,
        username: _smtpUsername.text.trim(),
        password: _smtpPassword.text,
        senderName: _senderName.text.trim(),
        senderAddress: _senderAddress.text.trim(),
        replyAddress: _replyAddress.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.initialConfig != null;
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
                    editing ? '编辑电子邮件' : '新增电子邮件',
                    style: zh(
                      theme.textTheme.headlineSmall!.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.xxs),
                  Text(
                    'SMTP 服务器与发件人配置。',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: widget.onCancel,
              style: RuQiButtonStyles.tertiary(context),
              icon: const Icon(Icons.arrow_back_rounded, size: 17),
              label: const Text('返回'),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _SectionCard(
          title: 'SMTP 服务器',
          children: [
            TextField(
              controller: _smtpAddress,
              decoration: const InputDecoration(
                labelText: 'SMTP地址',
                helperText: 'SMTP 服务器地址，用于用户邀请、密码重置。',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _smtpPort,
              decoration: const InputDecoration(
                labelText: 'SMTP端口',
                helperText: '你的 SMTP 服务器用于发送邮件的端口。',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            _RadioLabel('SMTP安全'),
            RadioGroup<EmailSecurity>(
              groupValue: _security,
              onChanged: (value) {
                if (value != null) {
                  setState(() => _security = value);
                }
              },
              child: Column(
                children: [
                  for (final security in EmailSecurity.values)
                    RadioListTile<EmailSecurity>(
                      value: security,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(security.label),
                    ),
                ],
              ),
            ),
            const SizedBox(height: RuQiSpacing.sm),
            TextField(
              controller: _smtpUsername,
              decoration: const InputDecoration(labelText: 'SMTP用户名'),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _smtpPassword,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'SMTP密码'),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        _SectionCard(
          title: '发件人',
          children: [
            TextField(
              controller: _senderName,
              decoration: const InputDecoration(
                labelText: '发件人',
                helperText: '用这个名字作为邮件发送人。',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _senderAddress,
              decoration: const InputDecoration(
                labelText: '选择地址',
                helperText: '用这个邮件地址作为邮件发送人。',
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _replyAddress,
              decoration: const InputDecoration(
                labelText: '回复地址',
                helperText: '你希望回复的电子邮件地址，如果与发件人地址不同。',
              ),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        _SectionCard(
          title: '发送测试邮件',
          children: [
            TextField(
              controller: _testContent,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: '测试内容',
                helperText: '发送测试邮件时，您希望发送的内容。',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: RuQiSpacing.sm),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton(
                onPressed: () {},
                style: RuQiButtonStyles.secondary(context),
                child: const Text('发送测试邮件'),
              ),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(
              onPressed: _clearForm,
              style: RuQiButtonStyles.tertiary(context),
              child: const Text('清除'),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            FilledButton(
              onPressed: _save,
              style: RuQiButtonStyles.primary(context),
              child: const Text('保存修改'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _RadioLabel extends StatelessWidget {
  const _RadioLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
