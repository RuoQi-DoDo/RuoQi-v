import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';
import 'package:ruoqi_platform_pc/system/channels_module/auth_login_settings_page/auth_login_settings_modal.dart';
import 'package:ruoqi_platform_pc/system/shared/status_badge.dart';

import 'policy_switches_modal.dart';

/// 设置-身份认证 业务正文。
///
/// 负责全局身份源、登录方式、注册方式和认证安全策略；具体外部连接器凭证
/// 在「渠道 → 身份渠道」中配置，消息模板在「验证消息」中配置。
class LoginRegistrationBody extends StatefulWidget {
  const LoginRegistrationBody({
    super.key,
    required this.onOpenVerificationMessages,
    this.onOpenIdentityChannel,
  });

  final VoidCallback onOpenVerificationMessages;
  final VoidCallback? onOpenIdentityChannel;

  @override
  State<LoginRegistrationBody> createState() => _LoginRegistrationBodyState();
}

class _LoginRegistrationBodyState extends State<LoginRegistrationBody> {
  _GlobalIdentitySource _globalSource = _GlobalIdentitySource.local;
  _ExternalIdentityProvider _externalProvider =
      _ExternalIdentityProvider.ferrisKey;
  final _configuredIdentitySources = <_ExternalIdentityProvider>{};
  final _configuredRuleProviders = <_ExternalIdentityProvider>{};

  Future<void> _changeGlobalAuth() async {
    final selection = await showDialog<_GlobalAuthSelection>(
      context: context,
      builder: (_) => _GlobalAuthDialog(
        source: _globalSource,
        provider: _externalProvider,
        configuredSources: _configuredIdentitySources,
        configuredRuleProviders: _configuredRuleProviders,
      ),
    );
    if (!mounted || selection == null) return;
    setState(() {
      _globalSource = selection.source;
      _externalProvider = selection.provider;
    });
  }

  Future<void> _configureExternalProvider(
    _ExternalIdentityProvider provider,
  ) async {
    final configured = await _showExternalIdentityRulesPanel(
      context,
      provider: provider,
    );
    if (!mounted || configured != true) return;
    setState(() => _configuredRuleProviders.add(provider));
  }

  Future<void> _configureLocalAuth() {
    return showSystemSettingsPanel<void>(
      context,
      title: '本地认证设置',
      child: _LocalIdentityRulesBody(
        onOpenVerificationMessages: widget.onOpenVerificationMessages,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        Text(
          '身份认证',
          style: zh(
            theme.textTheme.headlineSmall!.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: RuQiSpacing.xxs),
        Text(
          '全站认证方式与使用规则；连接配置由「身份渠道」管理。',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        _CurrentGlobalAuthCard(
          source: _globalSource,
          provider: _externalProvider,
          sourceConfigured: _configuredIdentitySources.contains(
            _externalProvider,
          ),
          ruleConfigured: _configuredRuleProviders.contains(_externalProvider),
          onChange: _changeGlobalAuth,
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('认证方式'),
        const SizedBox(height: RuQiSpacing.sm),
        _LocalIdentityConfigCard(
          key: const ValueKey('login-local-provider'),
          active: _globalSource == _GlobalIdentitySource.local,
          onConfigure: _configureLocalAuth,
        ),
        const SizedBox(height: RuQiSpacing.md),
        _ExternalIdentityConfig(
          activeProvider: _globalSource == _GlobalIdentitySource.external
              ? _externalProvider
              : null,
          configuredSources: _configuredIdentitySources,
          configuredRuleProviders: _configuredRuleProviders,
          onConfigure: _configureExternalProvider,
          onOpenIdentityChannel: widget.onOpenIdentityChannel,
        ),
      ],
    );
  }
}

class _LocalIdentityRulesBody extends StatelessWidget {
  const _LocalIdentityRulesBody({required this.onOpenVerificationMessages});

  final VoidCallback onOpenVerificationMessages;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      children: [
        const _SectionTitle('登录方式'),
        const SizedBox(height: RuQiSpacing.sm),
        _MethodCard(
          title: '验证码 / 登录链接',
          description: '配置验证码登录、登录链接及有效期、重发和尝试次数。',
          icon: Icons.password_rounded,
          statusLabel: '已启用',
          metaLabel: '发送渠道与模板在验证消息配置',
          highlightStatus: true,
          onSetting: () => showVerificationLoginSettingsDialog(
            context,
            onOpenVerificationMessages: () {
              Navigator.of(context).pop();
              onOpenVerificationMessages();
            },
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '账号密码登录',
          description: '允许用户使用账号和密码完成登录。',
          icon: Icons.lock_outline_rounded,
          statusLabel: '已启用',
          metaLabel: '独立登录策略',
          highlightStatus: true,
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '账号密码登录 设置',
            switches: const [
              PolicySwitchSpec(
                '允许账号密码登录',
                '启用后，已有账户可使用账号和密码登录。',
                initialValue: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: 'Passkey / WebAuthn',
          description: '允许使用设备生物识别或硬件安全密钥登录。',
          icon: Icons.fingerprint_rounded,
          statusLabel: '未启用',
          metaLabel: '无密码登录与安全密钥',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: 'Passkey / WebAuthn 设置',
            switches: const [
              PolicySwitchSpec('允许 Passkey / WebAuthn 登录', '用户可使用平台通行密钥登录。'),
              PolicySwitchSpec('允许用户创建 Passkey', '登录后可在安全设置中注册设备通行密钥。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: 'MFA / TOTP',
          description: '启用多因素认证、动态口令和恢复码。',
          icon: Icons.security_rounded,
          statusLabel: '未启用',
          metaLabel: '二次验证与账号保护',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: 'MFA / TOTP 设置',
            switches: const [
              PolicySwitchSpec('启用 MFA / TOTP', '用户可绑定动态口令作为二次验证。'),
              PolicySwitchSpec('管理员可要求成员开启 MFA', '高风险角色可强制启用多因素认证。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '第三方授权登录',
          description: '允许用户通过 Google 或 Telegram 授权完成登录。',
          icon: Icons.hub_outlined,
          statusLabel: '未启用',
          metaLabel: 'Google / Telegram 登录可分别启用',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '第三方授权登录 设置',
            switches: const [
              PolicySwitchSpec('允许 Google 登录', '启用后，用户可通过 Google 授权登录已有账户。'),
              PolicySwitchSpec(
                '允许 Telegram 登录',
                '启用后，用户可通过 Telegram 授权登录已有账户。',
              ),
              PolicySwitchSpec(
                '允许第三方身份绑定已有账号',
                '已登录用户可将 Google 或 Telegram 身份绑定到当前平台账户。',
                initialValue: true,
              ),
            ],
            notice:
                'Google、Telegram 授权连接器凭证在「渠道 → 身份渠道」中配置；'
                '是否允许注册在「第三方授权注册」中单独启用。',
          ),
        ),
        const SizedBox(height: RuQiSpacing.lg),
        const _SectionTitle('注册方式'),
        const SizedBox(height: RuQiSpacing.sm),
        _MethodCard(
          title: '注册通用策略',
          description: '控制本地注册流程的通用准入规则。',
          icon: Icons.rule_folder_outlined,
          statusLabel: '可配置',
          metaLabel: '邀请码与本地注册准入',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '注册通用策略 设置',
            switches: const [
              PolicySwitchSpec('注册需要邀请码', '开启后，本地注册用户必须输入有效邀请码。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '手机号验证码注册',
          description: '允许新用户通过手机号验证码创建账户。',
          icon: Icons.sms_outlined,
          statusLabel: '未启用',
          metaLabel: '使用验证消息渠道',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '手机号验证码注册 设置',
            switches: const [
              PolicySwitchSpec('允许手机号验证码注册', '未注册手机号通过验证码确认后可创建账户。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '邮箱验证码注册',
          description: '允许新用户通过邮箱验证码或注册链接创建账户。',
          icon: Icons.mail_outline_rounded,
          statusLabel: '未启用',
          metaLabel: '使用验证消息渠道',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '邮箱验证码注册 设置',
            switches: const [
              PolicySwitchSpec('允许邮箱验证码注册', '未注册邮箱通过验证码或注册链接确认后可创建账户。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '账号密码注册',
          description: '允许新用户直接填写账号和密码创建账户。',
          icon: Icons.person_add_alt_1_outlined,
          statusLabel: '未启用',
          metaLabel: '密码注册策略',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '账号密码注册 设置',
            switches: const [
              PolicySwitchSpec('允许账号密码注册', '启用后，注册页展示账号密码注册入口。'),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        _MethodCard(
          title: '第三方授权注册',
          description: '允许通过 Google 或 Telegram 授权创建新账户。',
          icon: Icons.how_to_reg_outlined,
          statusLabel: '未启用',
          metaLabel: '登录与注册可分别启用',
          onSetting: () => showPolicySwitchesDialog(
            context,
            title: '第三方授权注册 设置',
            switches: const [
              PolicySwitchSpec('允许 Google 授权注册', '首次使用 Google 授权时自动创建平台账户。'),
              PolicySwitchSpec(
                '允许 Telegram 授权注册',
                '首次使用 Telegram 授权时自动创建平台账户。',
              ),
              PolicySwitchSpec(
                '第三方首次登录自动注册',
                '未匹配到本地账户时，完成第三方授权后自动创建新账户。',
                initialValue: true,
              ),
            ],
            notice: '第三方连接器凭证在「渠道 → 身份渠道」中配置。',
          ),
        ),
      ],
    );
  }
}

enum _GlobalIdentitySource { local, external }

enum _ExternalIdentityProvider {
  ferrisKey('FerrisKey', '全站用户统一跳转 FerrisKey 完成验证。'),
  oidc('OIDC', '全站用户统一跳转 OIDC 身份提供方完成验证。'),
  saml('SAML 2.0', '全站用户统一跳转 SAML 2.0 身份提供方完成验证。'),
  ldap('LDAP / Active Directory', '全站用户在登录页输入账号密码，由目录服务校验。');

  const _ExternalIdentityProvider(this.label, this.loginFlow);

  final String label;
  final String loginFlow;

  bool get usesRedirect => this != _ExternalIdentityProvider.ldap;

  String get ruleScope =>
      usesRedirect ? '统一跳转 · 账号映射 · 应急管理员' : '目录认证 · 账号映射 · 应急管理员';

  IconData get icon => switch (this) {
    _ExternalIdentityProvider.ferrisKey => Icons.verified_user_outlined,
    _ExternalIdentityProvider.oidc => Icons.key_outlined,
    _ExternalIdentityProvider.saml => Icons.business_outlined,
    _ExternalIdentityProvider.ldap => Icons.account_tree_outlined,
  };
}

class _GlobalAuthSelection {
  const _GlobalAuthSelection({required this.source, required this.provider});

  final _GlobalIdentitySource source;
  final _ExternalIdentityProvider provider;
}

class _CurrentGlobalAuthCard extends StatelessWidget {
  const _CurrentGlobalAuthCard({
    required this.source,
    required this.provider,
    required this.sourceConfigured,
    required this.ruleConfigured,
    required this.onChange,
  });

  final _GlobalIdentitySource source;
  final _ExternalIdentityProvider provider;
  final bool sourceConfigured;
  final bool ruleConfigured;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isExternal = source == _GlobalIdentitySource.external;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  '当前认证方式',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.sm),
                Icon(
                  Icons.admin_panel_settings_outlined,
                  size: 18,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: RuQiSpacing.xs),
                Text(
                  isExternal ? '外部认证 · ${provider.label}' : '本地认证',
                  key: const ValueKey('login-current-global-auth'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isExternal) ...[
                  const SizedBox(width: RuQiSpacing.sm),
                  _StatusBadge(
                    key: const ValueKey('login-global-source-status'),
                    label: sourceConfigured ? '身份源已配置' : '身份源未配置',
                    tone: sourceConfigured
                        ? StatusTone.success
                        : StatusTone.warning,
                  ),
                  const SizedBox(width: RuQiSpacing.xs),
                  _StatusBadge(
                    key: const ValueKey('login-global-auth-status'),
                    label: ruleConfigured ? '规则已配置' : '规则待配置',
                    tone: ruleConfigured ? StatusTone.success : null,
                  ),
                ],
                const Spacer(),
                OutlinedButton(
                  key: const ValueKey('login-global-source-change'),
                  onPressed: onChange,
                  child: const Text('更换'),
                ),
              ],
            ),
            const SizedBox(height: RuQiSpacing.sm),
            Text(
              isExternal
                  ? '${provider.loginFlow}同时保留应急管理员本地登录。'
                  : '全站使用平台本地账号。',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlobalAuthDialog extends StatefulWidget {
  const _GlobalAuthDialog({
    required this.source,
    required this.provider,
    required this.configuredSources,
    required this.configuredRuleProviders,
  });

  final _GlobalIdentitySource source;
  final _ExternalIdentityProvider provider;
  final Set<_ExternalIdentityProvider> configuredSources;
  final Set<_ExternalIdentityProvider> configuredRuleProviders;

  @override
  State<_GlobalAuthDialog> createState() => _GlobalAuthDialogState();
}

class _GlobalAuthDialogState extends State<_GlobalAuthDialog> {
  late _GlobalIdentitySource _source;
  late _ExternalIdentityProvider _provider;

  @override
  void initState() {
    super.initState();
    _source = widget.source;
    _provider = widget.provider;
  }

  bool get _changed =>
      _source != widget.source ||
      (_source == _GlobalIdentitySource.external &&
          _provider != widget.provider);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AlertDialog(
      key: const ValueKey('login-global-source-dialog'),
      title: const Text('选择认证方式'),
      content: SizedBox(
        width: 560,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _AuthChoiceCard(
                key: const ValueKey('login-global-source-option-local'),
                selected: _source == _GlobalIdentitySource.local,
                title: '本地认证',
                description: '使用平台账号完成认证。',
                onTap: () =>
                    setState(() => _source = _GlobalIdentitySource.local),
              ),
              const SizedBox(height: RuQiSpacing.sm),
              _AuthChoiceCard(
                key: const ValueKey('login-global-source-option-external'),
                selected: _source == _GlobalIdentitySource.external,
                title: '外部认证',
                description: '使用已配置的外部身份渠道。',
                onTap: () =>
                    setState(() => _source = _GlobalIdentitySource.external),
              ),
              if (_source == _GlobalIdentitySource.external) ...[
                const SizedBox(height: RuQiSpacing.lg),
                Text(
                  '外部认证规则',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.sm),
                for (final item in _ExternalIdentityProvider.values) ...[
                  _AuthChoiceCard(
                    key: ValueKey('login-global-provider-option-${item.name}'),
                    selected: _provider == item,
                    title: item.label,
                    description:
                        '${widget.configuredSources.contains(item) ? '身份源已配置' : '身份源未配置'} · ${item.ruleScope}',
                    trailing: widget.configuredRuleProviders.contains(item)
                        ? '规则已配置'
                        : '规则待配置',
                    onTap: () => setState(() => _provider = item),
                  ),
                  if (item != _ExternalIdentityProvider.values.last)
                    const SizedBox(height: RuQiSpacing.sm),
                ],
                const SizedBox(height: RuQiSpacing.md),
                Container(
                  padding: const EdgeInsets.all(RuQiSpacing.sm),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: scheme.primary.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Text(
                    widget.configuredSources.contains(_provider)
                        ? '身份源已配置，可应用该认证方式。'
                        : '身份源未配置，请先前往「身份渠道」完成连接配置。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          style: RuQiButtonStyles.tertiary(context),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(
          key: const ValueKey('login-global-source-apply'),
          style: RuQiButtonStyles.primary(context),
          onPressed: _changed
              ? () => Navigator.of(context).pop(
                  _GlobalAuthSelection(source: _source, provider: _provider),
                )
              : null,
          child: const Text('应用'),
        ),
      ],
    );
  }
}

class _AuthChoiceCard extends StatelessWidget {
  const _AuthChoiceCard({
    super.key,
    required this.selected,
    required this.title,
    required this.description,
    required this.onTap,
    this.trailing,
  });

  final bool selected;
  final String title;
  final String description;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: selected
          ? scheme.primaryContainer.withValues(alpha: 0.55)
          : scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(RuQiSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                size: 21,
                color: selected ? scheme.primary : scheme.outline,
              ),
              const SizedBox(width: RuQiSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: RuQiSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    trailing!,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LocalIdentityConfigCard extends StatelessWidget {
  const _LocalIdentityConfigCard({
    super.key,
    required this.active,
    required this.onConfigure,
  });

  final bool active;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.md),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.admin_panel_settings_outlined,
                size: 21,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: RuQiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '本地认证',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: RuQiSpacing.sm),
                      _StatusBadge(
                        label: active ? '当前使用' : '未启用',
                        highlighted: active,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '账号密码、验证码、Passkey、MFA 与注册规则。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            TextButton(
              onPressed: onConfigure,
              style: RuQiButtonStyles.link(context),
              child: const Text('设置'),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    super.key,
    required this.label,
    this.highlighted = false,
    this.tone,
  });

  final String label;
  final bool highlighted;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ext = theme.extension<RuQiThemeExtension>();
    final semanticColor = switch (tone) {
      StatusTone.success => ext?.success,
      StatusTone.warning => ext?.warning,
      StatusTone.error => scheme.error,
      StatusTone.info => ext?.info,
      StatusTone.neutral => scheme.onSurfaceVariant,
      null => null,
    };
    final foreground =
        semanticColor ??
        (highlighted ? scheme.primary : scheme.onSurfaceVariant);
    final background = semanticColor != null
        ? semanticColor.withValues(alpha: 0.12)
        : highlighted
        ? scheme.primaryContainer
        : scheme.surfaceContainerHigh;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: semanticColor != null || highlighted
              ? FontWeight.w600
              : null,
        ),
      ),
    );
  }
}

class _ExternalIdentityConfig extends StatelessWidget {
  const _ExternalIdentityConfig({
    required this.activeProvider,
    required this.configuredSources,
    required this.configuredRuleProviders,
    required this.onConfigure,
    required this.onOpenIdentityChannel,
  });

  final _ExternalIdentityProvider? activeProvider;
  final Set<_ExternalIdentityProvider> configuredSources;
  final Set<_ExternalIdentityProvider> configuredRuleProviders;
  final ValueChanged<_ExternalIdentityProvider> onConfigure;
  final VoidCallback? onOpenIdentityChannel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(RuQiSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 21,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: RuQiSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '外部认证',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (activeProvider != null) ...[
                            const SizedBox(width: RuQiSpacing.sm),
                            _StatusBadge(
                              label: '当前：${activeProvider!.label}',
                              highlighted: true,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '基于身份渠道 · 登录入口 · 账号映射 · 应急管理员',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (onOpenIdentityChannel != null) ...[
                  const SizedBox(width: RuQiSpacing.sm),
                  TextButton.icon(
                    key: const ValueKey('login-configure-identity-channel'),
                    onPressed: onOpenIdentityChannel,
                    style: RuQiButtonStyles.link(context),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                    label: const Text('身份渠道'),
                  ),
                ],
              ],
            ),
            const SizedBox(height: RuQiSpacing.sm),
            Divider(height: 1, color: scheme.outlineVariant),
            const SizedBox(height: RuQiSpacing.xs),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < _ExternalIdentityProvider.values.length;
                    index++
                  ) ...[
                    _ExternalRuleRow(
                      key: ValueKey(
                        'login-external-provider-${_ExternalIdentityProvider.values[index].name}',
                      ),
                      provider: _ExternalIdentityProvider.values[index],
                      active:
                          activeProvider ==
                          _ExternalIdentityProvider.values[index],
                      sourceConfigured: configuredSources.contains(
                        _ExternalIdentityProvider.values[index],
                      ),
                      ruleConfigured: configuredRuleProviders.contains(
                        _ExternalIdentityProvider.values[index],
                      ),
                      onConfigure: () =>
                          onConfigure(_ExternalIdentityProvider.values[index]),
                    ),
                    if (index != _ExternalIdentityProvider.values.length - 1)
                      Divider(
                        height: 1,
                        indent: 62,
                        color: scheme.outlineVariant,
                      ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExternalRuleRow extends StatelessWidget {
  const _ExternalRuleRow({
    super.key,
    required this.provider,
    required this.active,
    required this.sourceConfigured,
    required this.ruleConfigured,
    required this.onConfigure,
  });

  final _ExternalIdentityProvider provider;
  final bool active;
  final bool sourceConfigured;
  final bool ruleConfigured;
  final VoidCallback onConfigure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusLabel = active
        ? '当前使用'
        : ruleConfigured
        ? '规则已配置'
        : '规则待配置';
    return Container(
      color: active
          ? scheme.primaryContainer.withValues(alpha: 0.34)
          : scheme.surface,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: active
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(
              provider.icon,
              size: 18,
              color: active ? scheme.primary : scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: Text(
              provider.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          _StatusBadge(
            label: sourceConfigured ? '身份源已配置' : '身份源未配置',
            tone: sourceConfigured ? StatusTone.success : StatusTone.warning,
          ),
          const SizedBox(width: RuQiSpacing.xs),
          _StatusBadge(
            label: statusLabel,
            highlighted: active,
            tone: !active && ruleConfigured ? StatusTone.success : null,
          ),
          const SizedBox(width: RuQiSpacing.xs),
          TextButton(
            onPressed: onConfigure,
            style: RuQiButtonStyles.link(context),
            child: const Text('设置'),
          ),
        ],
      ),
    );
  }
}

Future<bool?> _showExternalIdentityRulesPanel(
  BuildContext context, {
  required _ExternalIdentityProvider provider,
}) {
  return showSystemSettingsPanel<bool>(
    context,
    title: '${provider.label} 使用规则',
    child: _ExternalIdentityRulesForm(provider: provider),
  );
}

class _ExternalRuleGroup {
  const _ExternalRuleGroup(this.title, this.switches);

  final String title;
  final List<PolicySwitchSpec> switches;
}

class _ExternalIdentityRulesForm extends StatefulWidget {
  const _ExternalIdentityRulesForm({required this.provider});

  final _ExternalIdentityProvider provider;

  @override
  State<_ExternalIdentityRulesForm> createState() =>
      _ExternalIdentityRulesFormState();
}

class _ExternalIdentityRulesFormState
    extends State<_ExternalIdentityRulesForm> {
  late final List<_ExternalRuleGroup> _groups;
  late final Map<String, bool> _values;

  @override
  void initState() {
    super.initState();
    _groups = _buildGroups(widget.provider);
    _values = {
      for (final group in _groups)
        for (final item in group.switches) item.label: item.initialValue,
    };
  }

  List<_ExternalRuleGroup> _buildGroups(_ExternalIdentityProvider provider) {
    return [
      _ExternalRuleGroup(
        provider.usesRedirect ? '统一登录入口' : '目录认证入口',
        provider.usesRedirect
            ? [
                PolicySwitchSpec(
                  '启用 ${provider.label} 统一登录',
                  '登录页直接跳转 ${provider.label}，不在平台内展示账号密码输入框。',
                  initialValue: true,
                ),
                const PolicySwitchSpec(
                  '自动跳转外部身份源',
                  '用户访问登录页时无需再次点击登录按钮。',
                  initialValue: true,
                ),
              ]
            : [
                PolicySwitchSpec(
                  '启用 ${provider.label} 目录认证',
                  '平台登录页接收账号密码并向目录服务校验。',
                  initialValue: true,
                ),
                const PolicySwitchSpec(
                  '允许用户绑定企业目录账号',
                  '平台账号可绑定到 LDAP / Active Directory 中的唯一账号。',
                ),
              ],
      ),
      _ExternalRuleGroup('账号创建与映射', [
        PolicySwitchSpec(
          '首次登录自动创建账号',
          '${provider.label} 返回未知用户时自动创建平台账号。',
          initialValue: true,
        ),
        const PolicySwitchSpec(
          '按已验证邮箱关联已有账号',
          '身份提供方返回已验证邮箱时，可关联平台已有账户。',
          initialValue: true,
        ),
        const PolicySwitchSpec(
          '同步昵称和邮箱',
          '每次登录时更新用户的昵称与邮箱信息。',
          initialValue: true,
        ),
        PolicySwitchSpec('同步角色和租户映射', '从 ${provider.label} claims 同步租户和默认角色。'),
      ]),
      const _ExternalRuleGroup('应急管理员登录', [
        PolicySwitchSpec(
          '保留本地应急管理员入口',
          '外部身份源不可用时允许应急管理员登录。',
          initialValue: true,
        ),
        PolicySwitchSpec('记录应急登录审计日志', '使用应急入口时强制记录安全事件。', initialValue: true),
      ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(RuQiSpacing.md),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.provider.loginFlow,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '连接参数由「身份渠道」维护，这里只配置使用规则。',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                for (
                  var groupIndex = 0;
                  groupIndex < _groups.length;
                  groupIndex++
                ) ...[
                  _SectionTitle(_groups[groupIndex].title),
                  const SizedBox(height: RuQiSpacing.xs),
                  for (final item in _groups[groupIndex].switches)
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: _values[item.label]!,
                      onChanged: (value) =>
                          setState(() => _values[item.label] = value),
                      title: Text(item.label),
                      subtitle: Text(
                        item.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  if (groupIndex != _groups.length - 1)
                    const SizedBox(height: RuQiSpacing.sm),
                ],
                const SizedBox(height: RuQiSpacing.sm),
                Text(
                  '保存后，请在顶部切换并应用该认证方式。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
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
                onPressed: () => Navigator.of(context).pop(false),
                style: RuQiButtonStyles.tertiary(context),
                child: const Text('取消'),
              ),
              const SizedBox(width: RuQiSpacing.sm),
              FilledButton(
                key: ValueKey(
                  'login-external-provider-save-${widget.provider.name}',
                ),
                onPressed: () => Navigator.of(context).pop(true),
                style: RuQiButtonStyles.primary(context),
                child: const Text('保存规则'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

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

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.title,
    required this.description,
    required this.icon,
    required this.statusLabel,
    required this.metaLabel,
    required this.onSetting,
    this.highlightStatus = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final String statusLabel;
  final String metaLabel;
  final VoidCallback onSetting;
  final bool highlightStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              child: Icon(icon, size: 22, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: RuQiSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: RuQiSpacing.sm,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: highlightStatus
                              ? theme.colorScheme.primaryContainer
                              : theme.colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          statusLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: highlightStatus
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        metaLabel,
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
