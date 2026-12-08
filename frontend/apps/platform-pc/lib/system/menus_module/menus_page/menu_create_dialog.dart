import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import 'menu_models.dart';

Future<MenuItem?> showMenuCreateDialog(
  BuildContext context, {
  required List<String> menuOptions,
  String parent = '根目录',
  String initialType = '顶菜单',
}) {
  return showDialog<MenuItem>(
    context: context,
    barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: 0.48),
    builder: (_) => _MenuCreateDialog(
      menuOptions: menuOptions,
      parent: parent,
      initialType: initialType,
    ),
  );
}

class _MenuCreateDialog extends StatefulWidget {
  const _MenuCreateDialog({
    required this.menuOptions,
    required this.parent,
    required this.initialType,
  });

  final List<String> menuOptions;
  final String parent;
  final String initialType;

  @override
  State<_MenuCreateDialog> createState() => _MenuCreateDialogState();
}

class _MenuCreateDialogState extends State<_MenuCreateDialog> {
  late final TextEditingController _name;
  late final TextEditingController _icon;
  late final TextEditingController _url;
  late final TextEditingController _componentPath;
  late final TextEditingController _permissionKey;
  late final TextEditingController _sort;
  late String _parent;
  late String _type;
  bool _hidden = false;
  bool _single = false;
  String _openMode = '内联框架';
  String _urlType = '内部URL';

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _icon = TextEditingController();
    _url = TextEditingController();
    _componentPath = TextEditingController();
    _permissionKey = TextEditingController();
    _sort = TextEditingController(text: '0');
    _parent = widget.parent;
    _type = widget.initialType;
  }

  @override
  void dispose() {
    _name.dispose();
    _icon.dispose();
    _url.dispose();
    _componentPath.dispose();
    _permissionKey.dispose();
    _sort.dispose();
    super.dispose();
  }

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(
      MenuItem(
        name: name,
        type: _type,
        parent: _parent,
        sort: int.tryParse(_sort.text) ?? 0,
        icon: _icon.text.trim(),
        componentPath: _componentPath.text.trim(),
        permissionKey: _permissionKey.text.trim(),
        url: _url.text.trim(),
        hidden: _hidden,
        leaf: _single,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parentOptions = {'根目录', ...widget.menuOptions}.toList();
    return Dialog(
      insetPadding: const EdgeInsets.all(RuQiSpacing.xl),
      backgroundColor: theme.colorScheme.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520, maxHeight: 780),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RuQiSpacing.xl,
                RuQiSpacing.lg,
                RuQiSpacing.md,
                RuQiSpacing.md,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '添加',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: '关闭',
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(RuQiSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: parentOptions.contains(_parent)
                          ? _parent
                          : '根目录',
                      decoration: const InputDecoration(labelText: '* 上级区域'),
                      items: [
                        for (final option in parentOptions)
                          DropdownMenuItem(value: option, child: Text(option)),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _parent = value);
                      },
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    TextField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: '* 菜单名称',
                        hintText: '名称',
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    _LabeledRadioGroup<String>(
                      label: '* 类型',
                      value: _type,
                      options: const [
                        ('顶菜单', '顶菜单'),
                        ('左菜单', '左菜单'),
                        ('按钮', '按钮'),
                      ],
                      onChanged: (value) => setState(() => _type = value),
                    ),
                    const SizedBox(height: RuQiSpacing.md),
                    if (_type == '按钮') ...[
                      TextField(
                        controller: _permissionKey,
                        decoration: const InputDecoration(
                          labelText: '* 权限标识',
                          hintText: '如 system:menu:add',
                        ),
                      ),
                    ] else ...[
                      TextField(
                        controller: _icon,
                        decoration: const InputDecoration(
                          labelText: '图标',
                          hintText: '点击选择/上传',
                        ),
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      _LabeledRadioGroup<bool>(
                        label: '是否隐藏',
                        value: _hidden,
                        options: const [('是', true), ('否', false)],
                        onChanged: (value) => setState(() => _hidden = value),
                      ),
                      _LabeledRadioGroup<bool>(
                        label: '是否单个',
                        value: _single,
                        options: const [('是', true), ('否', false)],
                        onChanged: (value) => setState(() => _single = value),
                      ),
                      _LabeledRadioGroup<String>(
                        label: '打开方式',
                        value: _openMode,
                        options: const [('内联框架', '内联框架'), ('新开页签', '新开页签')],
                        onChanged: (value) => setState(() => _openMode = value),
                      ),
                      _LabeledRadioGroup<String>(
                        label: 'URL 类型',
                        value: _urlType,
                        options: const [('内部URL', '内部URL'), ('外部URL', '外部URL')],
                        onChanged: (value) => setState(() => _urlType = value),
                      ),
                      const SizedBox(height: RuQiSpacing.sm),
                      TextField(
                        controller: _url,
                        decoration: const InputDecoration(
                          labelText: '* 网页URL',
                          hintText: 'URL',
                        ),
                      ),
                      const SizedBox(height: RuQiSpacing.md),
                      TextField(
                        controller: _componentPath,
                        decoration: const InputDecoration(
                          labelText: '* 组件路径',
                          hintText: '/layout/page/index',
                        ),
                      ),
                    ],
                    const SizedBox(height: RuQiSpacing.md),
                    TextField(
                      controller: _sort,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '排序',
                        hintText: '0',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Divider(height: 1, color: theme.colorScheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.all(RuQiSpacing.lg),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('取消'),
                  ),
                  const SizedBox(width: RuQiSpacing.xs),
                  FilledButton(
                    style: RuQiButtonStyles.primary(context),
                    onPressed: _save,
                    child: const Text('保存'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabeledRadioGroup<T> extends StatelessWidget {
  const _LabeledRadioGroup({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<(String, T)> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: RuQiSpacing.xxs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: RuQiSpacing.xxs),
          Wrap(
            spacing: RuQiSpacing.lg,
            runSpacing: RuQiSpacing.xs,
            children: [
              for (final (optionLabel, optionValue) in options)
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => onChanged(optionValue),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          optionValue == value
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          size: 17,
                          color: optionValue == value
                              ? theme.colorScheme.primary
                              : theme.colorScheme.outline,
                        ),
                        const SizedBox(width: RuQiSpacing.xxs),
                        Text(
                          optionLabel,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
