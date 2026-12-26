import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'search_field.dart';
import 'theme/tokens.dart';

/// 全局浮动标签输入框。
///
/// 默认使用 [FloatingLabelBehavior.auto]：未聚焦且为空时标签在输入框内，
/// 获得焦点或已有内容后自动移动到描边上。
class RuQiTextField extends StatelessWidget {
  const RuQiTextField({
    super.key,
    this.controller,
    this.label,
    this.isRequired = false,
    this.hintText,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.textInputAction,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.focusNode,
    this.autofocus = false,
    this.readOnly = false,
    this.enabled = true,
    this.obscureText = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.contentPadding,
  });

  final TextEditingController? controller;
  final String? label;
  final bool isRequired;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final bool autofocus;
  final bool readOnly;
  final bool enabled;
  final bool obscureText;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onTap: onTap,
      autofocus: autofocus,
      readOnly: readOnly,
      enabled: enabled,
      obscureText: obscureText,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      decoration: InputDecoration(
        labelText: _displayLabel,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        contentPadding: contentPadding,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        alignLabelWithHint: maxLines > 1,
      ),
    );
  }

  String? get _displayLabel {
    final value = label?.trim();
    if (value == null || value.isEmpty) return null;
    if (!isRequired || value.startsWith('*')) return value;
    return '* $value';
  }
}

/// 全局下拉选项。
class RuQiSelectOption<T> {
  const RuQiSelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// 全局浮动标签下拉选择框。
class RuQiSelectField<T> extends StatelessWidget {
  const RuQiSelectField({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.label,
    this.isRequired = false,
    this.hintText,
    this.helperText,
    this.errorText,
    this.enabled = true,
    this.isExpanded = true,
    this.menuMaxHeight,
  });

  final T value;
  final List<RuQiSelectOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? label;
  final bool isRequired;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final bool enabled;
  final bool isExpanded;
  final double? menuMaxHeight;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: isExpanded,
      menuMaxHeight: menuMaxHeight,
      decoration: InputDecoration(
        labelText: _displayLabel,
        hintText: hintText,
        helperText: helperText,
        errorText: errorText,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
      items: [
        for (final option in options)
          DropdownMenuItem<T>(value: option.value, child: Text(option.label)),
      ],
      onChanged: enabled ? onChanged : null,
    );
  }

  String? get _displayLabel {
    final value = label?.trim();
    if (value == null || value.isEmpty) return null;
    if (!isRequired || value.startsWith('*')) return value;
    return '* $value';
  }
}

/// 全局浮动标签搜索选择框。
///
/// 触发器复用全局 [InputDecorationTheme]，展开后使用统一 [RuQiSearchField]
/// 输入关键词并实时过滤选项。
class RuQiSearchSelect<T> extends StatefulWidget {
  const RuQiSearchSelect({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.label,
    this.hintText = '搜索',
    this.emptyText = '暂无选项',
    this.noMatchText = '无匹配结果',
    this.width = 220,
    this.menuWidth = 260,
    this.menuMaxHeight = 240,
    this.enabled = true,
    this.keyPrefix,
  });

  final T value;
  final List<RuQiSelectOption<T>> options;
  final ValueChanged<T?> onChanged;
  final String? label;
  final String hintText;
  final String emptyText;
  final String noMatchText;
  final double width;
  final double menuWidth;
  final double menuMaxHeight;
  final bool enabled;
  final String? keyPrefix;

  @override
  State<RuQiSearchSelect<T>> createState() => _RuQiSearchSelectState<T>();
}

class _RuQiSearchSelectState<T> extends State<RuQiSearchSelect<T>> {
  final _menuController = MenuController();
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<RuQiSelectOption<T>> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return [
      for (final option in widget.options)
        if (option.label.toLowerCase().contains(query) ||
            option.value.toString().toLowerCase().contains(query))
          option,
    ];
  }

  Key? _key(String suffix) {
    final prefix = widget.keyPrefix;
    return prefix == null ? null : ValueKey('$prefix-$suffix');
  }

  void _toggleMenu() {
    if (_menuController.isOpen) {
      _menuController.close();
      return;
    }
    _searchController.clear();
    setState(() => _query = '');
    _menuController.open();
  }

  void _select(RuQiSelectOption<T> option) {
    widget.onChanged(option.value);
    _menuController.close();
    _searchController.clear();
    if (mounted) {
      setState(() => _query = '');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final selected = switch (widget.options) {
      [] => null,
      final options => options.firstWhere(
        (option) => option.value == widget.value,
        orElse: () => options.first,
      ),
    };
    final interactive = widget.enabled && widget.options.isNotEmpty;
    final filtered = _filtered;
    return MenuAnchor(
      controller: _menuController,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colorScheme.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(RuQiSpacing.sm)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(RuQiSpacing.xs),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        SizedBox(
          width: widget.menuWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RuQiSearchField(
                key: _key('search'),
                controller: _searchController,
                hintText: widget.hintText,
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: RuQiSpacing.xs),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(RuQiSpacing.md),
                  child: Text(
                    widget.noMatchText,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              else
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: widget.menuMaxHeight),
                  child: SingleChildScrollView(
                    primary: false,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final option in filtered)
                          MenuItemButton(
                            key: _key('option-${option.label}'),
                            onPressed: () => _select(option),
                            leadingIcon: SizedBox(
                              width: 18,
                              child: option.value == selected?.value
                                  ? Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: colorScheme.primary,
                                    )
                                  : null,
                            ),
                            style: ButtonStyle(
                              minimumSize: WidgetStatePropertyAll(
                                Size(widget.menuWidth, 40),
                              ),
                              padding: const WidgetStatePropertyAll(
                                EdgeInsets.symmetric(
                                  horizontal: RuQiSpacing.sm,
                                ),
                              ),
                              backgroundColor: WidgetStatePropertyAll(
                                option.value == selected?.value
                                    ? colorScheme.primaryContainer
                                    : Colors.transparent,
                              ),
                              foregroundColor: WidgetStatePropertyAll(
                                option.value == selected?.value
                                    ? colorScheme.primary
                                    : colorScheme.onSurface,
                              ),
                              shape: WidgetStatePropertyAll(
                                RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                option.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
      builder: (context, controller, child) => SizedBox(
        width: widget.width,
        child: MouseRegion(
          cursor: interactive
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: InkWell(
            key: _key('trigger'),
            borderRadius: BorderRadius.circular(6),
            onTap: interactive ? _toggleMenu : null,
            child: InputDecorator(
              isEmpty: false,
              decoration: InputDecoration(
                labelText: widget.label,
                enabled: interactive,
                suffixIcon: const Icon(Icons.arrow_drop_down_rounded, size: 20),
              ),
              child: Text(
                selected?.label ?? widget.emptyText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: interactive
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.38),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
