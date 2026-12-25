import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'panels.dart';

InputDecoration appInputDecoration({
  String? hint,
  String? error,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    isDense: true,
    filled: true,
    fillColor: AppColors.fieldFill,
    hintText: hint,
    hintMaxLines: 2,
    hintStyle: const TextStyle(fontSize: 13, color: AppColors.textHint),
    errorText: error,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
    enabledBorder: border(AppColors.border),
    focusedBorder: border(Colors.white),
    errorBorder: border(AppColors.danger),
    focusedErrorBorder: border(AppColors.danger),
  );
}

/// 上に項目名、下に補足を置いた入力欄の枠
class FieldBlock extends StatelessWidget {
  final String label;
  final Widget child;
  final String? helper;

  const FieldBlock({
    super.key,
    required this.label,
    required this.child,
    this.helper,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: MetaText(label),
            ),
            child,
            if (helper != null) MetaText(helper!),
          ],
        ),
      );
}

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? hint;
  final String? error;
  final int maxLines;
  final bool digitsOnly;
  final TextAlign textAlign;
  final TextStyle? style;
  final Widget? suffixIcon;
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;

  const AppTextField({
    super.key,
    required this.controller,
    this.hint,
    this.error,
    this.maxLines = 1,
    this.digitsOnly = false,
    this.textAlign = TextAlign.start,
    this.style,
    this.suffixIcon,
    this.onTap,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        maxLines: maxLines,
        readOnly: onTap != null,
        onTap: onTap,
        onChanged: onChanged,
        textAlign: textAlign,
        style: style ?? const TextStyle(fontSize: 13),
        keyboardType: digitsOnly ? TextInputType.number : null,
        inputFormatters:
            digitsOnly ? [FilteringTextInputFormatter.digitsOnly] : null,
        decoration: appInputDecoration(
          hint: hint,
          error: error,
          suffixIcon: suffixIcon,
        ),
      );
}

/// 値を親が持つドロップダウン
class AppDropdown<T> extends StatelessWidget {
  final T? value;
  final List<(T, String)> options;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? error;

  const AppDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.error,
  });

  @override
  Widget build(BuildContext context) => InputDecorator(
        decoration: appInputDecoration(error: error),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            isDense: true,
            dropdownColor: AppColors.surface,
            borderRadius: BorderRadius.circular(13),
            style: const TextStyle(fontSize: 13, color: Colors.white),
            hint: hint == null
                ? null
                : Text(
                    hint!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textHint,
                    ),
                  ),
            items: [
              for (final (optionValue, label) in options)
                DropdownMenuItem<T>(value: optionValue, child: Text(label)),
            ],
            onChanged: onChanged,
          ),
        ),
      );
}

/// 選択式のチップ
class SelectChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const SelectChip(
    this.label, {
    super.key,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? Colors.white : AppColors.chipFill,
          shape: const StadiumBorder(
            side: BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: selected ? AppColors.navy : Colors.white,
                ),
              ),
            ),
          ),
        ),
      );
}

class ChipWrap extends StatelessWidget {
  final List<Widget> children;

  const ChipWrap({super.key, required this.children});

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 6, runSpacing: 6, children: children);
}
