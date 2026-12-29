import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';
import 'package:ruoqi_platform_pc/system/settings_content_dialog.dart';
import 'package:ruoqi_platform_pc/system/shared/user_management_widgets.dart';

import 'domain_models.dart';

/// 打开应用域新增 / 编辑面板。
Future<ApplicationDomainDefinition?> showDomainEditPanel(
  BuildContext context, {
  ApplicationDomainDefinition? domain,
}) {
  return showSystemSettingsPanel<ApplicationDomainDefinition>(
    context,
    title: domain == null ? '登记应用域' : '编辑应用域',
    child: _DomainEditForm(domain: domain),
  );
}

class _DomainEditForm extends StatefulWidget {
  const _DomainEditForm({this.domain});

  final ApplicationDomainDefinition? domain;

  @override
  State<_DomainEditForm> createState() => _DomainEditFormState();
}

class _DomainEditFormState extends State<_DomainEditForm> {
  late final TextEditingController _code;
  late final TextEditingController _title;
  late final TextEditingController _systemName;
  late final TextEditingController _description;
  late final TextEditingController _sortNo;
  late ApplicationDomainCategory _category;
  late ApplicationDomainLifecycle _lifecycle;
  late bool _subscriptionEnabled;
  late bool _accessEnabled;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final domain = widget.domain;
    _code = TextEditingController(text: domain?.code ?? '');
    _title = TextEditingController(text: domain?.title ?? '');
    _systemName = TextEditingController(text: domain?.systemName ?? '');
    _description = TextEditingController(text: domain?.description ?? '');
    _sortNo = TextEditingController(text: '${domain?.sortNo ?? 50}');
    _category = domain?.category ?? ApplicationDomainCategory.business;
    _lifecycle = domain?.lifecycle ?? ApplicationDomainLifecycle.active;
    _subscriptionEnabled = domain?.subscriptionEnabled ?? true;
    _accessEnabled = domain?.accessEnabled ?? true;
  }

  @override
  void dispose() {
    _code.dispose();
    _title.dispose();
    _systemName.dispose();
    _description.dispose();
    _sortNo.dispose();
    super.dispose();
  }

  String _normalizeCode(String value) {
    return value.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]+'), '_');
  }

  void _save() {
    final code = _normalizeCode(_code.text);
    final title = _title.text.trim();
    final systemName = _systemName.text.trim();
    if (code.isEmpty || title.isEmpty || systemName.isEmpty) {
      setState(() => _errorText = '域编码、应用域名称和系统名称不能为空');
      return;
    }

    final platformInternal =
        _category == ApplicationDomainCategory.platformInternal;
    final planned = _lifecycle == ApplicationDomainLifecycle.planned;
    final current = widget.domain;
    final builtIn = current?.isBuiltIn ?? false;
    Navigator.of(context).pop(
      ApplicationDomainDefinition(
        code: current?.code ?? code,
        title: title,
        systemName: systemName,
        description: _description.text.trim(),
        icon: current?.icon ?? Icons.widgets_outlined,
        category: builtIn ? current!.category : _category,
        isBuiltIn: builtIn,
        lifecycle: builtIn ? ApplicationDomainLifecycle.active : _lifecycle,
        subscriptionEnabled: builtIn || platformInternal || planned
            ? false
            : _subscriptionEnabled,
        accessEnabled: builtIn || platformInternal || planned
            ? false
            : _accessEnabled,
        sortNo: int.tryParse(_sortNo.text.trim()) ?? current?.sortNo ?? 50,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final editing = widget.domain != null;
    final builtIn = widget.domain?.isBuiltIn ?? false;
    final platformInternal =
        _category == ApplicationDomainCategory.platformInternal;
    final planned = _lifecycle == ApplicationDomainLifecycle.planned;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (builtIn) ...[
                  Container(
                    padding: const EdgeInsets.all(RuQiSpacing.md),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Text(
                      '平台域是系统基础，只能由平台运营账号访问，不能停用或删除。'
                      '这里仅允许维护展示名称、说明和排序。',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.lg),
                ],
                Text(
                  '应用域代表一个系统或业务能力边界。WMS 管理后台、货主后台和'
                  ' PDA 都是仓储域下的门户或客户端。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: RuQiTextField(
                        controller: _code,
                        label: '域编码',
                        hintText: '如 wms',
                        isRequired: true,
                        readOnly: editing,
                        helperText: editing ? '域编码创建后不可修改' : '使用小写字母、数字和下划线',
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    Expanded(
                      child: RuQiTextField(
                        controller: _sortNo,
                        label: '展示排序',
                        hintText: '数字越小越靠前',
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: RuQiTextField(
                        controller: _title,
                        label: '应用域名称',
                        hintText: '如 仓储域',
                        isRequired: true,
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    Expanded(
                      child: RuQiTextField(
                        controller: _systemName,
                        label: '系统名称',
                        hintText: '如 WMS',
                        isRequired: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.md),
                if (builtIn) ...[
                  const _ReadonlyField(label: '域类型', value: '平台内部域'),
                  const SizedBox(height: RuQiSpacing.md),
                  const _ReadonlyField(label: '生命周期', value: '基础常驻'),
                ] else ...[
                  RuQiSelectField<ApplicationDomainCategory>(
                    value: _category,
                    label: '域类型',
                    options: [
                      for (final category in ApplicationDomainCategory.values)
                        RuQiSelectOption(
                          value: category,
                          label: category.label,
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _category = value;
                        if (value ==
                            ApplicationDomainCategory.platformInternal) {
                          _subscriptionEnabled = false;
                          _accessEnabled = false;
                        }
                      });
                    },
                  ),
                  const SizedBox(height: RuQiSpacing.md),
                  RuQiSelectField<ApplicationDomainLifecycle>(
                    value: _lifecycle,
                    label: '生命周期',
                    options: [
                      for (final lifecycle in ApplicationDomainLifecycle.values)
                        RuQiSelectOption(
                          value: lifecycle,
                          label: lifecycle.label,
                        ),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        _lifecycle = value;
                        if (value == ApplicationDomainLifecycle.planned) {
                          _subscriptionEnabled = false;
                          _accessEnabled = false;
                        }
                      });
                    },
                  ),
                ],
                const SizedBox(height: RuQiSpacing.md),
                RuQiTextField(
                  controller: _description,
                  label: '说明',
                  hintText: '说明该应用域承载的业务能力',
                  maxLines: 4,
                ),
                const SizedBox(height: RuQiSpacing.md),
                SwitchListTile(
                  value: _subscriptionEnabled && !platformInternal && !planned,
                  onChanged: platformInternal || planned
                      ? null
                      : (value) => setState(() => _subscriptionEnabled = value),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('允许新租户订阅'),
                  subtitle: const Text('关闭后不再向新租户销售或开通该应用域。'),
                ),
                if (platformInternal)
                  const SwitchListTile(
                    value: false,
                    onChanged: null,
                    contentPadding: EdgeInsets.zero,
                    title: Text('仅平台用户访问'),
                    subtitle: Text('平台内部域不向租户开放，也不能停用。'),
                  )
                else
                  SwitchListTile(
                    value: _accessEnabled && !planned,
                    onChanged: planned
                        ? null
                        : (value) => setState(() => _accessEnabled = value),
                    contentPadding: EdgeInsets.zero,
                    title: const Text('允许租户访问'),
                    subtitle: const Text('关闭后保留订阅与数据，但暂停租户进入该应用域。'),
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
                const SizedBox(height: RuQiSpacing.md),
                Text(
                  '这里只维护应用域目录元数据。真正新增 WMS/TMS 等可运行系统，'
                  '仍需要研发接入对应服务、路由、菜单与权限。应用市场发布对象是'
                  '应用域，门户与客户端不直接作为市场商品。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        UserFormActions(
          confirmLabel: editing ? '保存修改' : '登记应用域',
          onConfirm: _save,
        ),
      ],
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  const _ReadonlyField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InputDecorator(
      decoration: InputDecoration(labelText: label, enabled: false),
      child: Text(
        value,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
