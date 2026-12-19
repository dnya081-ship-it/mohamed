import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    required this.controller,
    required this.label,
    super.key,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.focusNode,
    this.obscureText = false,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.onChanged,
    this.onFieldSubmitted,
    this.suffixIcon,
    this.serverError,
    this.useHintStyle = false,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final FocusNode? focusNode;
  final bool obscureText;
  final bool autocorrect;
  final bool enableSuggestions;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final Widget? suffixIcon;
  final String? serverError;

  /// Matches Codex sign-in mocks that use placeholder text instead of a
  /// floating label.
  final bool useHintStyle;

  @override
  Widget build(BuildContext context) {
    var decoration = InputDecoration(
      hintText: useHintStyle ? label : null,
      labelText: useHintStyle ? null : label,
      floatingLabelBehavior: useHintStyle
          ? FloatingLabelBehavior.never
          : FloatingLabelBehavior.auto,
      suffixIcon: suffixIcon,
    );
    if (serverError != null) {
      decoration = decoration.copyWith(errorText: serverError);
    }

    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: enableSuggestions,
      autofillHints: autofillHints,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
      decoration: decoration,
    );
  }
}
