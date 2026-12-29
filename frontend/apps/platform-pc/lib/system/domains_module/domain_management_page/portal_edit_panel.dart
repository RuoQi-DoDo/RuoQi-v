import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'domain_models.dart';

/// 打开门户 / 端新增或编辑面板。
Future<ApplicationPortalDefinition?> showPortalEditPanel(
  BuildContext context, {
  required List<ApplicationDomainDefinition> domains,
  ApplicationPortalDefinition? portal,
  String? initialDomainCode,
}) {
  return showSystemSettingsPanel<ApplicationPortalDefinition>(
    context,
    title: portal == null ? '新增门户 / 端' : '编辑门户 / 端',
    child: _PortalEditForm(
      domains: domains,
      portal: portal,
      initialDomainCode: initialDomainCode,
    ),
  );
}

class _PortalEditForm extends StatefulWidget {
  const _PortalEditForm({
    required this.domains,
    this.portal,
    this.initialDomainCode,
  });

  final List<ApplicationDomainDefinition> domains;
  final ApplicationPortalDefinition? portal;
  final String? initialDomainCode;

  @override
  State<_PortalEditForm> createState() => _PortalEditFormState();
}

class _PortalEditFormState extends State<_PortalEditForm> {
  late final TextEditingController _code;
  late final TextEditingController _name;
  late final TextEditingController _description;
  late String _domainCode;
  late PortalAccessBoundary _accessBoundary;
  late PortalClientType _clientType;
  late bool _enabled;
  String? _errorText;

  List<ApplicationDomainDefinition> get _availableDomains {
    final currentCode = widget.portal?.domainCode;
    return [
      for (final domain in widget.domains)
        if (domain.code == currentCode ||
            domain.lifecycle == ApplicationDomainLifecycle.active)
          domain,
    ];
  }

  @override
  void initState() {
    super.initState();
    final portal = widget.portal;
    final available = _availableDomains;
    _code = TextEditingController(text: portal?.code ?? '');
    _name = TextEditingController(text: portal?.name ?? '');
    _description = TextEditingController(text: portal?.description ?? '');
    _accessBoundary = portal?.accessBoundary ?? PortalAccessBoundary.team;
    _clientType = portal?.clientType ?? PortalClientType.web;
    _enabled = portal?.enabled ?? true;
    _domainCode = portal?.domainCode ?? _defaultDomainCode(available);
  }

  String _defaultDomainCode(List<ApplicationDomainDefinition> available) {
    final preferred = widget.initialDomainCode;
    if (preferred != null &&
        available.any((domain) => domain.code == preferred)) {
      return preferred;
    }
    for (final domain in available) {
      if (domain.category == ApplicationDomainCategory.business) {
        return domain.code;
      }
    }
    return available.isEmpty ? '' : available.first.code;
  }

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  String _normalizeCode(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]+'), '_');
  }

  void _save() {
    final code = _normalizeCode(_code.text);
    final name = _name.text.trim();
    if (_domainCode.isEmpty || code.isEmpty || name.isEmpty) {
      setState(() => _errorText = '所属应用域、门户编码和门户名称不能为空');
      return;
    }
    final current = widget.portal;
    final builtIn = current?.isBuiltIn ?? false;
    Navigator.of(context).pop(
      ApplicationPortalDefinition(
        code: current?.code ?? code,
        domainCode: _domainCode,
        name: name,
        description: _description.text.trim(),
        accessBoundary: builtIn
            ? PortalAccessBoundary.platform
            : _accessBoundary,
        clientType: _clientType,
        enabled: builtIn ? true : _enabled,
        isBuiltIn: builtIn,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.portal != null;
    final builtIn = widget.portal?.isBuiltIn ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '门户代表独立的账号、权限或入驻边界。同一门户的 Web、PDA、'
                  ' H5 等入口通过“客户端类型”区分；如果 PDA 与管理后台共用账号'
                  '和角色，后续应收敛为同一门户下的客户端。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                RuQiSelectField<String>(
                  value: _domainCode,
                  label: '所属应用域',
                  enabled: !editing,
                  options: [
                    for (final domain in _availableDomains)
                      RuQiSelectOption(
                        value: domain.code,
                        label: '${domain.title} / ${domain.systemName}',
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _domainCode = value);
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: RuQiTextField(
                        controller: _name,
                        label: '门户名称',
                        hintText: '如 WMS 管理后台',
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    Expanded(
                      child: RuQiTextField(
                        controller: _code,
                        label: '门户编码',
                        hintText: '如 wms_admin',
                        isRequired: true,
                        readOnly: editing,
                        helperText: editing ? '门户编码创建后不可修改' : '同一应用域内唯一',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<PortalAccessBoundary>(
                  value: _accessBoundary,
                  label: '访问边界',
                  enabled: !builtIn,
                  options: [
                    for (final boundary in PortalAccessBoundary.values)
                      RuQiSelectOption(
                        value: boundary,
                        label: '${boundary.label} · ${boundary.description}',
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _accessBoundary = value);
                    }
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiSelectField<PortalClientType>(
                  value: _clientType,
                  label: '客户端类型',
                  options: [
                    for (final clientType in PortalClientType.values)
                      RuQiSelectOption(
                        value: clientType,
                        label: clientType.label,
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _clientType = value);
                    }
                  },
                ),
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  controller: _description,
                  label: '说明',
                  hintText: '说明该门户的使用对象与职责',
                  maxLines: 4,
                ),
                const SizedBox(height: RuQiSpacing.md),
                if (builtIn)
                  const SwitchListTile(
                    value: true,
                    onChanged: null,
                    contentPadding: EdgeInsets.zero,
                    title: Text('系统基础门户'),
                    subtitle: Text('仅平台用户访问，不能停用或删除。'),
                  )
                else
                  SwitchListTile(
                    value: _enabled,
                    onChanged: (value) => setState(() => _enabled = value),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('启用该门户'),
                    subtitle: const Text('停用后保留历史数据，但用户不能继续进入。'),
                  ),
                if (_errorText != null) ...[
                  const SizedBox(height: RuQiSpacing.sm),
                  Text(
                    _errorText!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        UserFormActions(
          confirmLabel: editing ? '保存修改' : '新增门户',
          onConfirm: _save,
        ),
      ],
    );
  }
}
