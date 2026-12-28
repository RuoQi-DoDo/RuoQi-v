import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/channels_module/email_settings_page/email_models.dart';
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
  late bool _ottEnabled;
  late bool _whatsappEnabled;
  late bool _telegramEnabled;
  late bool _inheritCommon;
  String? _validationError;
  late VerificationChannelGroup _selectedGroup;
  late String _selectedEmailChannelId;
  late final Map<VerificationSmsProvider, bool> _smsProviderEnabled;
  late final Map<VerificationSmsProvider, int> _smsProviderPriorities;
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
    _inheritCommon = !widget.item.isCommon && widget.item.inheritCommon;
    _emailEnabled = email?.enabled ?? false;
    _smsEnabled = sms?.enabled ?? false;
    _whatsappEnabled = whatsapp?.enabled ?? false;
    _telegramEnabled = telegram?.enabled ?? false;
    _ottEnabled = _whatsappEnabled || _telegramEnabled;
    _selectedGroup = _emailEnabled
        ? VerificationChannelGroup.email
        : _smsEnabled
        ? VerificationChannelGroup.sms
        : VerificationChannelGroup.ott;
    _selectedEmailChannelId = email?.channelId ?? 'default';
    _smsProviderEnabled = Map.of(
      sms?.providerEnabled ??
          const {
            VerificationSmsProvider.tencent: false,
            VerificationSmsProvider.aliyun: true,
            VerificationSmsProvider.arkesel: false,
          },
    );
    _smsProviderPriorities = Map.of(
      sms?.providerPriorities ??
          const {
            VerificationSmsProvider.tencent: 2,
            VerificationSmsProvider.aliyun: 1,
            VerificationSmsProvider.arkesel: 3,
          },
    );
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

  bool _isGroupEnabled(VerificationChannelGroup group) {
    return switch (group) {
      VerificationChannelGroup.email => _emailEnabled,
      VerificationChannelGroup.sms => _smsEnabled,
      VerificationChannelGroup.ott => _ottEnabled,
    };
  }

  void _setGroupEnabled(VerificationChannelGroup group, bool value) {
    setState(() {
      _validationError = null;
      switch (group) {
        case VerificationChannelGroup.email:
          _emailEnabled = value;
          if (value) {
            _selectedGroup = group;
          }
        case VerificationChannelGroup.sms:
          _smsEnabled = value;
          if (value && !_smsProviderEnabled.values.any((enabled) => enabled)) {
            _smsProviderEnabled[VerificationSmsProvider.aliyun] = true;
          }
          if (value) {
            _selectedGroup = group;
          }
        case VerificationChannelGroup.ott:
          _ottEnabled = value;
          if (value) {
            if (!_whatsappEnabled && !_telegramEnabled) {
              _whatsappEnabled = true;
            }
            _selectedGroup = group;
          } else {
            _whatsappEnabled = false;
            _telegramEnabled = false;
          }
      }
    });
  }

  void _setSmsProviderPriority(VerificationSmsProvider provider, int priority) {
    final current = _smsProviderPriorities[provider];
    if (current == null || current == priority) {
      return;
    }
    final other = _smsProviderPriorities.entries.firstWhere(
      (entry) => entry.value == priority,
    );
    setState(() {
      _validationError = null;
      _smsProviderPriorities[provider] = priority;
      _smsProviderPriorities[other.key] = current;
    });
  }

  void _setSmsProviderEnabled(VerificationSmsProvider provider, bool value) {
    setState(() {
      _validationError = null;
      _smsProviderEnabled[provider] = value;
      if (value) {
        _smsEnabled = true;
      } else if (!_smsProviderEnabled.values.any((enabled) => enabled)) {
        _smsEnabled = false;
      }
    });
  }

  void _setWhatsappEnabled(bool value) {
    setState(() {
      _validationError = null;
      _whatsappEnabled = value;
      _ottEnabled = _whatsappEnabled || _telegramEnabled;
    });
  }

  void _setTelegramEnabled(bool value) {
    setState(() {
      _validationError = null;
      _telegramEnabled = value;
      _ottEnabled = _whatsappEnabled || _telegramEnabled;
    });
  }

  String? _validateConfiguration() {
    if (_inheritCommon && !widget.item.isCommon) {
      return null;
    }
    final errors = <String>[];
    if (!_emailEnabled && !_smsEnabled && !_ottEnabled) {
      errors.add('请至少启用一个发送渠道');
    }
    if (_emailEnabled && _emailBody.text.trim().isEmpty) {
      errors.add('电子邮件已启用，请填写邮件正文模板');
    }
    if (_smsEnabled) {
      if ((_smsProviderEnabled[VerificationSmsProvider.tencent] ?? false) &&
          _tencentTemplateId.text.trim().isEmpty) {
        errors.add('腾讯云短信已启用，请填写模板 ID');
      }
      if ((_smsProviderEnabled[VerificationSmsProvider.aliyun] ?? false) &&
          _aliyunTemplateId.text.trim().isEmpty) {
        errors.add('阿里云短信已启用，请填写模板 ID');
      }
      if ((_smsProviderEnabled[VerificationSmsProvider.arkesel] ?? false) &&
          _smsBody.text.trim().isEmpty) {
        errors.add('Arkesel 已启用，请填写短信内容');
      }
    }
    if (_ottEnabled) {
      if (_whatsappEnabled && _whatsappTemplateName.text.trim().isEmpty) {
        errors.add('WhatsApp 已启用，请填写模板名称');
      }
      if (_whatsappEnabled && _whatsappLanguageCode.text.trim().isEmpty) {
        errors.add('WhatsApp 已启用，请填写语言代码');
      }
      if (_telegramEnabled && _telegramBody.text.trim().isEmpty) {
        errors.add('Telegram 已启用，请填写消息内容');
      }
    }
    return errors.isEmpty ? null : errors.join('；');
  }

  String get _smsSendOrder {
    final providers =
        VerificationSmsProvider.values
            .where((provider) => _smsProviderEnabled[provider] ?? false)
            .toList()
          ..sort(
            (a, b) => (_smsProviderPriorities[a] ?? a.index + 1).compareTo(
              _smsProviderPriorities[b] ?? b.index + 1,
            ),
          );
    if (providers.isEmpty) {
      return '当前未启用任何短信服务商';
    }
    return '当前发送顺序：${providers.map((provider) {
      final priority = _smsProviderPriorities[provider] ?? provider.index + 1;
      return '${_smsProviderLabel(provider)} P$priority';
    }).join(' → ')}';
  }

  void _save() {
    final error = _validateConfiguration();
    if (error != null) {
      setState(() => _validationError = error);
      return;
    }
    Navigator.of(context).pop();
  }

  void _selectGroup(VerificationChannelGroup group) {
    setState(() => _selectedGroup = group);
  }

  Widget _buildEmailConfig(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupLabel('电子邮件模板'),
        const SizedBox(height: RuQiSpacing.xs),
        DropdownButtonFormField<String>(
          key: ValueKey('verification-email-channel-$_selectedEmailChannelId'),
          initialValue: _selectedEmailChannelId,
          isExpanded: true,
          decoration: const InputDecoration(
            labelText: '发送邮箱渠道',
            helperText: '从「渠道 → 电子邮件」中配置的邮箱渠道里选择。',
          ),
          items: [
            for (final config in defaultEmailServerConfigs)
              DropdownMenuItem(
                value: config.id,
                child: Text('${config.displayName} · ${config.senderAddress}'),
              ),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => _selectedEmailChannelId = value);
            }
          },
        ),
        const SizedBox(height: RuQiSpacing.md),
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
    );
  }

  Widget _buildSmsConfig(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupLabel('短信模板与优先级'),
        const SizedBox(height: RuQiSpacing.xs),
        Text(
          '可同时启用多家短信服务商；发送失败时按优先级从小到大自动切换。',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RuQiSpacing.sm,
            vertical: RuQiSpacing.xs,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(
                Icons.route_outlined,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: RuQiSpacing.xs),
              Expanded(
                child: Text(
                  _smsSendOrder,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        _SmsProviderHeader(
          provider: VerificationSmsProvider.tencent,
          label: '腾讯云短信',
          enabled:
              _smsProviderEnabled[VerificationSmsProvider.tencent] ?? false,
          priority:
              _smsProviderPriorities[VerificationSmsProvider.tencent] ?? 2,
          onEnabledChanged: (value) =>
              _setSmsProviderEnabled(VerificationSmsProvider.tencent, value),
          onPriorityChanged: (priority) => _setSmsProviderPriority(
            VerificationSmsProvider.tencent,
            priority,
          ),
        ),
        if (_smsProviderEnabled[VerificationSmsProvider.tencent] ?? false) ...[
          const SizedBox(height: RuQiSpacing.xs),
          _ChannelField(
            label: '腾讯云短信模板',
            controller: _tencentTemplateId,
            fieldLabel: '模板 ID*',
            helper:
                '使用腾讯云短信，需要填写模板 ID；'
                '若模板 ID 填写错误，无法保存提交短消息模板。'
                '注意必须是腾讯审核通过的模板 ID，'
                '短信内容以对应模板 ID 的短信内容为准。',
          ),
        ],
        const SizedBox(height: RuQiSpacing.md),
        _SmsProviderHeader(
          provider: VerificationSmsProvider.aliyun,
          label: '阿里云短信',
          enabled: _smsProviderEnabled[VerificationSmsProvider.aliyun] ?? true,
          priority: _smsProviderPriorities[VerificationSmsProvider.aliyun] ?? 1,
          onEnabledChanged: (value) =>
              _setSmsProviderEnabled(VerificationSmsProvider.aliyun, value),
          onPriorityChanged: (priority) =>
              _setSmsProviderPriority(VerificationSmsProvider.aliyun, priority),
        ),
        if (_smsProviderEnabled[VerificationSmsProvider.aliyun] ?? true) ...[
          const SizedBox(height: RuQiSpacing.xs),
          _ChannelField(
            label: '阿里云短信模板',
            controller: _aliyunTemplateId,
            fieldLabel: '模板 ID*',
            helper:
                '使用阿里云短信，需要填写模板 ID；'
                '若模板 ID 填写错误，无法保存提交短消息模板。'
                '注意必须是阿里云审核通过的模板 ID，'
                '短信内容以对应模板 ID 的短信内容为准。',
          ),
        ],
        const SizedBox(height: RuQiSpacing.md),
        _SmsProviderHeader(
          provider: VerificationSmsProvider.arkesel,
          label: 'Arkesel',
          enabled:
              _smsProviderEnabled[VerificationSmsProvider.arkesel] ?? false,
          priority:
              _smsProviderPriorities[VerificationSmsProvider.arkesel] ?? 3,
          onEnabledChanged: (value) =>
              _setSmsProviderEnabled(VerificationSmsProvider.arkesel, value),
          onPriorityChanged: (priority) => _setSmsProviderPriority(
            VerificationSmsProvider.arkesel,
            priority,
          ),
        ),
        if (_smsProviderEnabled[VerificationSmsProvider.arkesel] ?? false) ...[
          const SizedBox(height: RuQiSpacing.xs),
          _ChannelField(
            label: 'Arkesel模板',
            controller: _smsBody,
            fieldLabel: '短信内容*',
            helper: 'Arkesel 短信，直接编写短信内容，不需要内容备案。',
            multiline: true,
          ),
        ],
      ],
    );
  }

  Widget _buildOttConfig(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _GroupLabel('OTT消息渠道'),
        const SizedBox(height: RuQiSpacing.xs),
        Text(
          '可单独启用 WhatsApp、Telegram，并按需配置对应模板。',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        _ChannelToggleHeader(
          label: 'WhatsApp',
          value: _whatsappEnabled,
          onChanged: _setWhatsappEnabled,
        ),
        if (_whatsappEnabled) ...[
          const SizedBox(height: RuQiSpacing.xs),
          _ChannelField(
            label: 'Meta WhatsApp Business Platform',
            controller: _whatsappTemplateName,
            fieldLabel: '模板名称*',
            helper:
                '引用 Meta 审核通过的模板名称，'
                '例如 verify_copycode_v20250726。',
          ),
          const SizedBox(height: RuQiSpacing.md),
          _ChannelField(
            label: '模板语言',
            controller: _whatsappLanguageCode,
            fieldLabel: '语言代码*',
            helper: '与模板审核语言保持一致，例如 en、zh_CN。',
          ),
        ],
        const SizedBox(height: RuQiSpacing.md),
        _ChannelToggleHeader(
          label: 'Telegram',
          value: _telegramEnabled,
          onChanged: _setTelegramEnabled,
        ),
        if (_telegramEnabled) ...[
          const SizedBox(height: RuQiSpacing.xs),
          _ChannelField(
            label: 'Telegram Bot',
            controller: _telegramBody,
            fieldLabel: '消息内容*',
            helper:
                '仅向已关注 Bot 并绑定 chat_id 的用户发送，'
                '可使用上方场景变量。',
            multiline: true,
          ),
        ],
      ],
    );
  }

  Widget _buildSelectedChannel(BuildContext context) {
    if (!_isGroupEnabled(_selectedGroup)) {
      return _DisabledChannelNotice(label: _channelGroupLabel(_selectedGroup));
    }
    final theme = Theme.of(context);
    return switch (_selectedGroup) {
      VerificationChannelGroup.email => _buildEmailConfig(context),
      VerificationChannelGroup.sms => _buildSmsConfig(theme),
      VerificationChannelGroup.ott => _buildOttConfig(theme),
    };
  }

  Widget _buildConfigMode(ThemeData theme) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '配置方式',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: RuQiSpacing.sm),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.inventory_2_outlined, size: 17),
                  label: Text('继承通用验证'),
                ),
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.tune_rounded, size: 17),
                  label: Text('独立配置'),
                ),
              ],
              selected: {_inheritCommon},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                setState(() {
                  _inheritCommon = selection.first;
                  _validationError = null;
                });
              },
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Text(
              _inheritCommon
                  ? '使用通用验证中的渠道、模板和短信服务商优先级。'
                  : '当前场景保存独立的模板、发送渠道和短信服务商优先级。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCommonSummary(ThemeData theme) {
    final common = commonVerificationMessage;
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.verified_outlined,
                  size: 20,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  '当前继承「通用验证」',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.xs),
            Text(
              '当前场景的发送渠道、模板与短信优先级统一由通用验证维护。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: RuQiSpacing.sm),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final label in verificationChannelLabels(common))
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.sm),
            Text(
              '如需修改模板或渠道，请返回后编辑「通用验证」，或切换为独立配置。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<RuQiThemeExtension>();
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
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
                if (!widget.item.isCommon) ...[
                  _buildConfigMode(theme),
                  const SizedBox(height: RuQiSpacing.md),
                ],
                if (_inheritCommon && !widget.item.isCommon)
                  _buildCommonSummary(theme)
                else ...[
                  Text(
                    '发送渠道',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.xxs),
                  Text(
                    '点击卡片切换配置，开关控制该渠道是否参与发送。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.sm),
                  Row(
                    children: [
                      for (final (index, group)
                          in VerificationChannelGroup.values.indexed) ...[
                        Expanded(
                          child: _ChannelSelectorCard(
                            group: group,
                            label: _channelGroupLabel(group),
                            enabled: _isGroupEnabled(group),
                            selected: _selectedGroup == group,
                            onSelect: () => _selectGroup(group),
                            onEnabledChanged: (value) =>
                                _setGroupEnabled(group, value),
                          ),
                        ),
                        if (index < VerificationChannelGroup.values.length - 1)
                          const SizedBox(width: RuQiSpacing.sm),
                      ],
                    ],
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  _buildSelectedChannel(context),
                ],
              ],
            ),
          ),
        ),
        if (_validationError != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RuQiSpacing.lg,
              RuQiSpacing.sm,
              RuQiSpacing.lg,
              0,
            ),
            child: Container(
              key: const ValueKey('verification-save-error'),
              padding: const EdgeInsets.all(RuQiSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline_rounded,
                    size: 18,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: RuQiSpacing.xs),
                  Expanded(
                    child: Text(
                      _validationError!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Divider(height: 1, color: theme.colorScheme.outlineVariant),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RuQiSpacing.lg,
            RuQiSpacing.sm,
            RuQiSpacing.lg,
            RuQiSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: RuQiButtonStyles.tertiary(context),
                child: const Text('取消'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              FilledButton(
                onPressed: _save,
                style: RuQiButtonStyles.primary(context),
                child: const Text('保存修改'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _channelGroupLabel(VerificationChannelGroup group) {
  return switch (group) {
    VerificationChannelGroup.email => '电子邮件',
    VerificationChannelGroup.sms => '短信',
    VerificationChannelGroup.ott => 'OTT消息',
  };
}

String _smsProviderLabel(VerificationSmsProvider provider) {
  return switch (provider) {
    VerificationSmsProvider.tencent => '腾讯云短信',
    VerificationSmsProvider.aliyun => '阿里云短信',
    VerificationSmsProvider.arkesel => 'Arkesel',
  };
}

class _ChannelSelectorCard extends StatelessWidget {
  const _ChannelSelectorCard({
    required this.group,
    required this.label,
    required this.enabled,
    required this.selected,
    required this.onSelect,
    required this.onEnabledChanged,
  });

  final VerificationChannelGroup group;
  final String label;
  final bool enabled;
  final bool selected;
  final VoidCallback onSelect;
  final ValueChanged<bool> onEnabledChanged;

  IconData get _icon => switch (group) {
    VerificationChannelGroup.email => Icons.mail_outline_rounded,
    VerificationChannelGroup.sms => Icons.sms_outlined,
    VerificationChannelGroup.ott => Icons.chat_bubble_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: selected
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(
          color: selected
              ? theme.colorScheme.primary
              : theme.colorScheme.outlineVariant,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        key: ValueKey('verification-channel-card-${group.name}'),
        onTap: onSelect,
        child: Padding(
          padding: const EdgeInsets.all(RuQiSpacing.md),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.surface
                      : theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_icon, size: 19, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      enabled ? '已启用' : '未启用',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: enabled
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                key: ValueKey('verification-channel-switch-${group.name}'),
                value: enabled,
                onChanged: onEnabledChanged,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DisabledChannelNotice extends StatelessWidget {
  const _DisabledChannelNotice({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(RuQiSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: RuQiSpacing.xs),
          Expanded(
            child: Text(
              '$label未启用，开启上方开关后再配置模板。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmsProviderHeader extends StatelessWidget {
  const _SmsProviderHeader({
    required this.provider,
    required this.label,
    required this.enabled,
    required this.priority,
    required this.onEnabledChanged,
    required this.onPriorityChanged,
  });

  final VerificationSmsProvider provider;
  final String label;
  final bool enabled;
  final int priority;
  final ValueChanged<bool> onEnabledChanged;
  final ValueChanged<int> onPriorityChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            value: enabled,
            onChanged: onEnabledChanged,
            title: Text(
              label,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        Text(
          '优先级',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: RuQiSpacing.xs),
        DropdownButton<int>(
          key: ValueKey('verification-sms-priority-${provider.name}'),
          value: priority,
          underline: const SizedBox.shrink(),
          items: [
            for (var value = 1; value <= 3; value++)
              DropdownMenuItem(value: value, child: Text('$value')),
          ],
          onChanged: (value) {
            if (value != null) {
              onPriorityChanged(value);
            }
          },
        ),
      ],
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
