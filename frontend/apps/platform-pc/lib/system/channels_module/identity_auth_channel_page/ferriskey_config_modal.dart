import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

/// 打开 FerrisKey OIDC/SAML 配置面板。
Future<void> showFerrisKeyConfigPanel(BuildContext context) {
  return showSystemSettingsPanel(
    context,
    title: 'FerrisKey 配置',
    child: const FerrisKeyConfigForm(),
  );
}

class FerrisKeyConfigForm extends StatefulWidget {
  const FerrisKeyConfigForm({super.key});

  @override
  State<FerrisKeyConfigForm> createState() => _FerrisKeyConfigFormState();
}

class _FerrisKeyConfigFormState extends State<FerrisKeyConfigForm> {
  final _serverUrl = TextEditingController(text: 'https://sso.example.com');
  final _realm = TextEditingController(text: 'home');
  final _clientId = TextEditingController(text: 'ruoqi-platform');
  final _clientSecret = TextEditingController();
  final _redirectUri = TextEditingController(
    text: 'https://platform.example.com/auth/oidc/callback',
  );
  final _postLogoutUri = TextEditingController(
    text: 'https://platform.example.com/login',
  );
  final _backchannelLogoutUri = TextEditingController(
    text: 'https://platform.example.com/auth/oidc/backchannel-logout',
  );
  final _webOrigins = TextEditingController(
    text: 'https://platform.example.com',
  );
  final _scopes = TextEditingController(text: 'openid profile email');
  final _spEntityId = TextEditingController(text: 'ruoqi-platform');
  final _acsUrl = TextEditingController(
    text: 'https://platform.example.com/auth/saml/acs',
  );

  String _protocol = 'OIDC';
  String _clientAuth = 'Confidential';
  String _nameIdFormat = 'emailAddress';
  bool _requirePkce = true;
  bool _signAssertions = true;

  String get _baseUrl {
    final value = _serverUrl.text.trim().replaceAll(RegExp(r'/+$'), '');
    return value.isEmpty ? 'https://sso.example.com' : value;
  }

  String get _realmName {
    final value = _realm.text.trim();
    return value.isEmpty ? 'home' : value;
  }

  String get _issuer => '$_baseUrl/realms/$_realmName';
  String get _discovery => '$_issuer/.well-known/openid-configuration';
  String get _samlDescriptor => '$_issuer/protocol/saml/descriptor';

  @override
  void dispose() {
    _serverUrl.dispose();
    _realm.dispose();
    _clientId.dispose();
    _clientSecret.dispose();
    _redirectUri.dispose();
    _postLogoutUri.dispose();
    _backchannelLogoutUri.dispose();
    _webOrigins.dispose();
    _scopes.dispose();
    _spEntityId.dispose();
    _acsUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _InfoBanner(
                  text:
                      'RuoQi 作为服务提供方接入 FerrisKey。请先在 FerrisKey 控制台创建独立 Realm 和客户端；'
                      '协议、Client ID 与 Client Authentication 创建后不可修改。',
                ),
                const SizedBox(height: RuQiSpacing.lg),
                const _SectionTitle('部署信息'),
                const SizedBox(height: RuQiSpacing.sm),
                TextField(
                  key: const ValueKey('ferriskey-server-url'),
                  controller: _serverUrl,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: '服务地址（SERVER_PUBLIC_URL）',
                    hintText: 'https://sso.example.com',
                    helperText: 'SAML 必需；位于反向代理后时请填写浏览器实际访问的公网地址。',
                  ),
                ),
                const SizedBox(height: RuQiSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('ferriskey-realm'),
                        controller: _realm,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Realm',
                          hintText: 'home',
                          helperText: '建议为 RuoQi 创建独立 Realm，避免使用 master。',
                        ),
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        key: const ValueKey('ferriskey-protocol'),
                        initialValue: _protocol,
                        decoration: const InputDecoration(labelText: '协议'),
                        items: const [
                          DropdownMenuItem(
                            value: 'OIDC',
                            child: Text('OpenID Connect'),
                          ),
                          DropdownMenuItem(
                            value: 'SAML',
                            child: Text('SAML 2.0'),
                          ),
                        ],
                        onChanged: (value) =>
                            setState(() => _protocol = value ?? 'OIDC'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.lg),
                if (_protocol == 'OIDC')
                  ..._buildOidcFields()
                else
                  ..._buildSamlFields(),
                const SizedBox(height: RuQiSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(RuQiSpacing.md),
                  decoration: BoxDecoration(
                    color: scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: scheme.outlineVariant),
                  ),
                  child: Text(
                    _protocol == 'OIDC'
                        ? 'FerrisKey 新客户端默认要求 PKCE（S256）。Confidential 客户端使用 Client Secret，Public 客户端用于 SPA、移动端或 CLI，不保存 Secret。'
                        : 'FerrisKey 当前不校验 AuthnRequest 签名，WantAuthnRequestsSigned 必须保持关闭；断言有效期为 300 秒，允许 60 秒时钟偏差。',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        UserFormActions(
          confirmLabel: '保存配置',
          onConfirm: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  List<Widget> _buildOidcFields() {
    return [
      const _SectionTitle('OIDC 客户端配置'),
      const SizedBox(height: RuQiSpacing.sm),
      _ReadOnlyField(label: 'Issuer / Authority', value: _issuer),
      const SizedBox(height: RuQiSpacing.sm),
      _ReadOnlyField(label: 'Discovery Endpoint', value: _discovery),
      const SizedBox(height: RuQiSpacing.md),
      Row(
        children: [
          Expanded(
            child: TextField(
              key: const ValueKey('ferriskey-client-id'),
              controller: _clientId,
              decoration: const InputDecoration(
                labelText: 'Client ID',
                hintText: 'ruoqi-platform',
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: DropdownButtonFormField<String>(
              initialValue: _clientAuth,
              decoration: const InputDecoration(labelText: '客户端认证方式'),
              items: const [
                DropdownMenuItem(
                  value: 'Confidential',
                  child: Text('Confidential（Client Secret）'),
                ),
                DropdownMenuItem(value: 'Public', child: Text('Public（PKCE）')),
              ],
              onChanged: (value) => setState(() {
                _clientAuth = value ?? 'Confidential';
                if (_clientAuth == 'Public') {
                  _requirePkce = true;
                }
              }),
            ),
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      if (_clientAuth == 'Confidential') ...[
        TextField(
          key: const ValueKey('ferriskey-client-secret'),
          controller: _clientSecret,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Client Secret',
            hintText: '从 FerrisKey 客户端 Credentials 页面复制',
            helperText: '请保存在密钥管理系统中，不要提交到代码仓库。',
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
      ],
      TextField(
        key: const ValueKey('ferriskey-redirect-uri'),
        controller: _redirectUri,
        decoration: const InputDecoration(
          labelText: 'Redirect URI',
          hintText: 'https://platform.example.com/auth/oidc/callback',
          helperText: '必须与 FerrisKey 客户端 Access 页面中的回调地址完全一致。',
        ),
      ),
      const SizedBox(height: RuQiSpacing.md),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _postLogoutUri,
              decoration: const InputDecoration(
                labelText: 'Post-logout Redirect URI',
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: TextField(
              controller: _backchannelLogoutUri,
              decoration: const InputDecoration(
                labelText: 'Back-channel Logout URL',
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _webOrigins,
              decoration: const InputDecoration(labelText: 'Web Origins'),
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: TextField(
              key: const ValueKey('ferriskey-scopes'),
              controller: _scopes,
              decoration: const InputDecoration(
                labelText: 'Scopes',
                helperText: '常用：openid profile email',
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.sm),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Require PKCE（S256）'),
        subtitle: const Text(
          '授权码流程必须携带 code_challenge 和 code_challenge_method=S256。',
        ),
        value: _requirePkce,
        onChanged: _clientAuth == 'Public'
            ? null
            : (value) => setState(() => _requirePkce = value),
      ),
    ];
  }

  List<Widget> _buildSamlFields() {
    return [
      const _SectionTitle('SAML 服务提供方配置'),
      const SizedBox(height: RuQiSpacing.sm),
      _ReadOnlyField(label: 'IdP Entity ID', value: _issuer),
      const SizedBox(height: RuQiSpacing.sm),
      _ReadOnlyField(label: 'IdP Metadata URL', value: _samlDescriptor),
      const SizedBox(height: RuQiSpacing.md),
      Row(
        children: [
          Expanded(
            child: TextField(
              controller: _spEntityId,
              decoration: const InputDecoration(
                labelText: 'SP Entity ID',
                helperText: '必须与 FerrisKey 客户端配置完全一致。',
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.md),
          Expanded(
            child: TextField(
              controller: _acsUrl,
              decoration: const InputDecoration(labelText: 'ACS URL'),
            ),
          ),
        ],
      ),
      const SizedBox(height: RuQiSpacing.md),
      DropdownButtonFormField<String>(
        initialValue: _nameIdFormat,
        decoration: const InputDecoration(labelText: 'Name ID Format'),
        items: const [
          DropdownMenuItem(value: 'emailAddress', child: Text('emailAddress')),
          DropdownMenuItem(value: 'persistent', child: Text('persistent')),
          DropdownMenuItem(value: 'transient', child: Text('transient')),
          DropdownMenuItem(value: 'unspecified', child: Text('unspecified')),
        ],
        onChanged: (value) =>
            setState(() => _nameIdFormat = value ?? 'emailAddress'),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Sign Assertions'),
        subtitle: const Text('FerrisKey 会使用 Realm 签名密钥为每个断言签名。'),
        value: _signAssertions,
        onChanged: (value) => setState(() => _signAssertions = value),
      ),
      const SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Want AuthnRequests Signed'),
        subtitle: Text('FerrisKey 当前不校验 AuthnRequest 签名，必须保持关闭。'),
        value: false,
        onChanged: null,
      ),
    ];
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(RuQiSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: scheme.primary),
          const SizedBox(width: RuQiSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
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

class _ReadOnlyField extends StatelessWidget {
  const _ReadOnlyField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(labelText: label),
      child: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
