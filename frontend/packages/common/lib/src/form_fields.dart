import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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
