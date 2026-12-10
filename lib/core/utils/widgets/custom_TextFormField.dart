import 'package:flutter/material.dart';
import '../constants/app_color_constants.dart';

class CustomTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final Widget? prefixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final String? initialValue;
  final bool enabled;
  final int? maxLength;
  final TextInputAction? textInputAction;

  const CustomTextFormField({
    Key? key,
    this.controller,
    required this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.validator,
    this.initialValue,
    this.enabled = true,
    this.maxLength,
    this.textInputAction,
  })  : assert(
          initialValue == null || controller == null,
          'Cannot provide both initialValue and controller',
        ),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      autocorrect: false,
      enableSuggestions: false,
      validator: validator,
      enabled: enabled,
      maxLength: maxLength,
      buildCounter: (
        BuildContext context, {
        required int currentLength,
        required bool isFocused,
        int? maxLength,
      }) {
        return null;
      },
      decoration: InputDecoration(
        fillColor: Colors.white,
        filled: true,
        contentPadding: EdgeInsets.all(12),
        errorStyle: TextStyle(
          color: AppColors.primaryColororange,
          fontWeight: FontWeight.w600,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primaryColororange),
        ),
        hintText: hintText,
        hintStyle: TextStyle(
          color: Theme.of(context).focusColor.withOpacity(0.7),
        ),
        prefixIcon: prefixIcon,
        border: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColororange),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColororange),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColororange),
        ),
        disabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColororange),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primaryColororange),
        ),
      ),
    );
  }
}
