import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/channels_module/auth_login_settings_page/index.dart';
import 'package:ruoqi_platform_pc/system/channels_module/integration_channel_page/index.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'ferriskey_config_modal.dart';

enum _IdentityAuthTab { thirdParty, enterprise }

/// 渠道-身份认证渠道。
///
/// 统一管理第三方登录连接器和企业身份源，取代原来的 Auth 与 SSO 两个独立入口。
class IdentityAuthBody extends StatefulWidget {
  const IdentityAuthBody({super.key});

  @override
  State<IdentityAuthBody> createState() => _IdentityAuthBodyState();
}

class _IdentityAuthBodyState extends State<IdentityAuthBody> {
  _IdentityAuthTab _tab = _IdentityAuthTab.thirdParty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(RuQiSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const UserPageHeader(
            title: '身份认证渠道',
            description: '统一管理第三方登录连接器与企业身份源。',
          ),
          const SizedBox(height: RuQiSpacing.md),
          Row(
            children: [
              RuQiSegmentedTabs<_IdentityAuthTab>(
                items: const [
                  (_IdentityAuthTab.thirdParty, '第三方登录'),
                  (_IdentityAuthTab.enterprise, '企业身份源 / SSO'),
                ],
                selected: _tab,
                itemKey: (value) => ValueKey('identity-auth-tab-${value.name}'),
                onChanged: (value) => setState(() => _tab = value),
              ),
              const SizedBox(width: RuQiSpacing.md),
              Expanded(
                child: Text(
                  switch (_tab) {
                    _IdentityAuthTab.thirdParty => '面向普通用户的社交与开放平台登录。',
                    _IdentityAuthTab.enterprise => '企业单点登录、目录同步和统一 IAM 服务。',
                  },
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          Expanded(
            child: AnimatedSwitcher(
              duration: RuQiMotion.fast,
              child: KeyedSubtree(
                key: ValueKey(_tab),
                child: switch (_tab) {
                  _IdentityAuthTab.thirdParty => const ThirdPartyLoginTab(),
                  _IdentityAuthTab.enterprise => const _EnterpriseIdentityTab(),
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EnterpriseIdentityTab extends StatelessWidget {
  const _EnterpriseIdentityTab();

  static const _providers = [
    ChannelProviderItem(
      name: 'OIDC',
      description: '标准 OpenID Connect 单点登录。',
      endpoint: 'issuer/.well-known/openid-configuration',
    ),
    ChannelProviderItem(
      name: 'SAML 2.0',
      description: '企业 IdP 联合身份认证。',
      endpoint: 'sso/saml/metadata',
    ),
    ChannelProviderItem(
      name: 'LDAP / Active Directory',
      description: '企业目录账号同步与认证。',
      endpoint: 'ldap://directory.example.com',
    ),
    ChannelProviderItem(
      name: 'FerrisKey',
      description: '自托管 IAM，可作为全站统一身份源，也可仅用于指定租户 SSO。',
      endpoint: 'ghcr.io/ferriskey/ferriskey',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        Row(
          children: [
            Text(
              '企业身份源 / SSO',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: RuQiSpacing.sm),
            Text(
              '共 ${_providers.length} 个',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: RuQiSpacing.md),
        IntegrationProviderGrid(
          icon: Icons.verified_user_outlined,
          providers: _providers,
          onSetting: (provider) => provider.name == 'FerrisKey'
              ? () => showFerrisKeyConfigPanel(context)
              : null,
        ),
      ],
    );
  }
}
