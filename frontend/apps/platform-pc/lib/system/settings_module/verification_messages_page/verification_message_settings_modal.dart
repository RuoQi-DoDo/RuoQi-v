import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';

import 'verification_message_models.dart';

/// 打开验证消息设置面板（与内容区同尺寸）。
Future<void> showVerificationMessageSettingsDialog(
  BuildContext context,
  VerificationMessageItem item,
) {
  return showSystemSettingsPanel(
    context,
    title: '${item.name} 设置',
    child: VerificationMessageSettingsForm(item: item),
  );
}

/// 验证消息设置表单：主题、场景变量及各消息模板参数。
class VerificationMessageSettingsForm extends StatefulWidget {
  const VerificationMessageSettingsForm({super.key, required this.item});

  final VerificationMessageItem item;

  @override
  State<VerificationMessageSettingsForm> createState() =>
      _VerificationMessageSettingsFormState();
}

class _VerificationMessageSettingsFormState
    extends State<VerificationMessageSettingsForm> {
  late bool _emailEnabled;
  late bool _smsEnabled;
  late bool _whatsappEnabled;
  late bool _telegramEnabled;
  late final TextEditingController _subject;
  late final TextEditingController _sender;
  late final TextEditingController _emailBody;
  late final TextEditingController _tencentTemplateId;
  late final TextEditingController _aliyunTemplateId;
  late final TextEditingController _smsBody;
  late final TextEditingController _whatsappTemplateName;
  late final TextEditingController _whatsappLanguageCode;
  late final TextEditingController _telegramBody;

  @override
  void initState() {
    super.initState();
    _subject = TextEditingController(text: widget.item.subject);
    _sender = TextEditingController(text: widget.item.sender);
    final email = widget.item.channel<VerificationEmailChannel>();
    final sms = widget.item.channel<VerificationSmsChannel>();
    final whatsapp = widget.item.channel<VerificationWhatsappChannel>();
    final telegram = widget.item.channel<VerificationTelegramChannel>();
    _emailEnabled = email?.enabled ?? false;
    _smsEnabled = sms?.enabled ?? false;
    _whatsappEnabled = whatsapp?.enabled ?? false;
    _telegramEnabled = telegram?.enabled ?? false;
    _emailBody = TextEditingController(text: email?.body ?? '');
    _tencentTemplateId = TextEditingController(
      text: sms?.tencentTemplateId ?? '',
    );
    _aliyunTemplateId = TextEditingController(
      text: sms?.aliyunTemplateId ?? '',
    );
    _smsBody = TextEditingController(text: sms?.body ?? '');
    _whatsappTemplateName = TextEditingController(
      text: whatsapp?.templateName ?? '',
    );
    _whatsappLanguageCode = TextEditingController(
      text: whatsapp?.languageCode ?? 'en',
    );
    _telegramBody = TextEditingController(text: telegram?.body ?? '');
  }

  @override
  void dispose() {
    _subject.dispose();
    _sender.dispose();
    _emailBody.dispose();
    _tencentTemplateId.dispose();
    _aliyunTemplateId.dispose();
    _smsBody.dispose();
    _whatsappTemplateName.dispose();
    _whatsappLanguageCode.dispose();
    _telegramBody.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<RuQiThemeExtension>();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '场景变量：${widget.item.sceneVariables.join('、')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: ext?.inkMuted ?? theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          _ChannelToggleHeader(
            label: '电子邮件',
            value: _emailEnabled,
            onChanged: (value) => setState(() => _emailEnabled = value),
          ),
          if (_emailEnabled) ...[
            TextField(
              controller: _subject,
              decoration: InputDecoration(labelText: '主题', hintText: '邮件主题'),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _emailBody,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: '邮件正文模板',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: RuQiSpacing.md),
            TextField(
              controller: _sender,
              decoration: const InputDecoration(labelText: '发件人'),
            ),
          ],
          const SizedBox(height: RuQiSpacing.md),
          _ChannelToggleHeader(
            label: '短信',
            value: _smsEnabled,
            onChanged: (value) => setState(() => _smsEnabled = value),
          ),
          if (_smsEnabled) ...[
            const SizedBox(height: RuQiSpacing.xs),
            _ChannelField(
              label: '腾讯云短信',
              controller: _tencentTemplateId,
              fieldLabel: '模板 ID',
              helper:
                  '使用腾讯云短信，需要填写模板 ID；'
                  '若模板 ID 填写错误，无法保存提交短消息模板。'
                  '注意必须是腾讯审核通过的模板 ID，'
                  '短信内容以对应模板 ID 的短信内容为准。',
            ),
            const SizedBox(height: RuQiSpacing.md),
            _ChannelField(
              label: '阿里云短信',
              controller: _aliyunTemplateId,
              fieldLabel: '模板 ID',
              helper:
                  '使用阿里云短信，需要填写模板 ID；'
                  '若模板 ID 填写错误，无法保存提交短消息模板。'
                  '注意必须是阿里云审核通过的模板 ID，'
                  '短信内容以对应模板 ID 的短信内容为准。',
            ),
            const SizedBox(height: RuQiSpacing.md),
            _ChannelField(
              label: 'Arkesel',
              controller: _smsBody,
              fieldLabel: '短信内容',
              helper: 'Arkesel 短信，直接编写短信内容，不需要内容备案。',
              multiline: true,
            ),
          ],
          const SizedBox(height: RuQiSpacing.md),
          const _GroupLabel('OTT消息'),
          _ChannelToggleHeader(
            label: 'WhatsApp',
            value: _whatsappEnabled,
            onChanged: (value) => setState(() => _whatsappEnabled = value),
          ),
          if (_whatsappEnabled) ...[
            const SizedBox(height: RuQiSpacing.xs),
            _ChannelField(
              label: 'Meta WhatsApp Business Platform',
              controller: _whatsappTemplateName,
              fieldLabel: '模板名称',
              helper:
                  '引用 Meta 审核通过的模板名称，'
                  '例如 verify_copycode_v20250726。',
            ),
            const SizedBox(height: RuQiSpacing.md),
            _ChannelField(
              label: '模板语言',
              controller: _whatsappLanguageCode,
              fieldLabel: '语言代码',
              helper: '与模板审核语言保持一致，例如 en、zh_CN。',
            ),
          ],
          const SizedBox(height: RuQiSpacing.md),
          _ChannelToggleHeader(
            label: 'Telegram',
            value: _telegramEnabled,
            onChanged: (value) => setState(() => _telegramEnabled = value),
          ),
          if (_telegramEnabled) ...[
            const SizedBox(height: RuQiSpacing.xs),
            _ChannelField(
              label: 'Telegram Bot',
              controller: _telegramBody,
              fieldLabel: '消息内容',
              helper:
                  '仅向已关注 Bot 并绑定 chat_id 的用户发送，'
                  '可使用上方场景变量。',
              multiline: true,
            ),
          ],
          const SizedBox(height: RuQiSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.tertiary(context),
                child: const Text('取消'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.primary(context),
                child: const Text('保存修改'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ChannelToggleHeader extends StatelessWidget {
  const _ChannelToggleHeader({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SwitchListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      value: value,
      onChanged: onChanged,
      title: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label,
      style: theme.textTheme.titleSmall?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _ChannelField extends StatelessWidget {
  const _ChannelField({
    required this.label,
    required this.controller,
    required this.fieldLabel,
    required this.helper,
    this.multiline = false,
  });

  final String label;
  final TextEditingController controller;
  final String fieldLabel;
  final String helper;
  final bool multiline;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: RuQiSpacing.xs),
        TextField(
          controller: controller,
          maxLines: multiline ? 4 : 1,
          decoration: InputDecoration(
            labelText: fieldLabel,
            helperText: helper,
            alignLabelWithHint: multiline,
          ),
        ),
      ],
    );
  }
}
