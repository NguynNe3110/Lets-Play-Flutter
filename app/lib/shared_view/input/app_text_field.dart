import 'package:flutter/material.dart';

import '../../app.dart';

class AppTextField extends StatelessWidget {
  const AppTextField({
    this.title,
    this.hintText = '',
    this.suffixIcon,
    this.prefixKeoIcon,
    this.suffixKeoIcon,
    this.onSuffixTap,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.helperText,
    this.errorText,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.autofillHints,
    this.suffixTooltip,
    super.key,
  });

  final String? title;
  final String hintText;
  final SvgGenImage? suffixIcon;
  final KeoIconType? prefixKeoIcon;
  final KeoIconType? suffixKeoIcon;
  final VoidCallback? onSuffixTap;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final String? helperText;
  final String? errorText;
  final int minLines;
  final int? maxLines;
  final int? maxLength;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final bool autocorrect;
  final bool enableSuggestions;
  final Iterable<String>? autofillHints;
  final String? suffixTooltip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasError = errorText != null && errorText!.isNotEmpty;
    final radius = BorderRadius.circular(Dimens.d14.responsive());

    Widget? resolvedSuffix;
    if (suffixKeoIcon != null) {
      resolvedSuffix = IconButton(
        onPressed: onSuffixTap,
        tooltip: suffixTooltip,
        icon: KeoIcon(
          suffixKeoIcon!,
          size: Dimens.d18.responsive(),
          color: colors.secondaryTextColor,
        ),
      );
    } else if (suffixIcon != null) {
      resolvedSuffix = IconButton(
        onPressed: onSuffixTap,
        tooltip: suffixTooltip,
        icon: suffixIcon!.svg(
          width: Dimens.d18.responsive(),
          height: Dimens.d18.responsive(),
          colorFilter: ColorFilter.mode(colors.secondaryTextColor, BlendMode.srcIn),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null && title!.isNotEmpty) ...[
          Text(
            title!,
            style: AppTextStyles.button(color: colors.primaryTextColor),
          ),
          SizedBox(height: Dimens.d8.responsive()),
        ],
        TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onTap: onTap,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          minLines: minLines,
          maxLines: obscureText ? 1 : maxLines,
          maxLength: maxLength,
          obscureText: obscureText,
          readOnly: readOnly,
          enabled: enabled,
          autocorrect: autocorrect,
          enableSuggestions: enableSuggestions,
          autofillHints: autofillHints,
          style: AppTextStyles.body(color: colors.primaryTextColor),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: AppTextStyles.sub(color: colors.secondaryTextColor),
            filled: true,
            fillColor: colors.surfaceWhite,
            isDense: true,
            counterText: '',
            contentPadding: EdgeInsets.symmetric(
              horizontal: Dimens.d14.responsive(),
              vertical: Dimens.d13.responsive(),
            ),
            prefixIcon: prefixKeoIcon != null
                ? Padding(
                    padding: EdgeInsets.symmetric(horizontal: Dimens.d12.responsive()),
                    child: KeoIcon(
                      prefixKeoIcon!,
                      size: Dimens.d18.responsive(),
                      color: colors.secondaryTextColor,
                    ),
                  )
                : null,
            prefixIconConstraints: BoxConstraints(
              minWidth: Dimens.d40.responsive(),
              minHeight: Dimens.d40.responsive(),
            ),
            suffixIcon: resolvedSuffix,
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: colors.inputBorderColor, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: hasError ? colors.orangeColor : colors.inputBorderColor,
                width: 1,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(
                color: hasError ? colors.orangeColor : colors.primaryColor,
                width: Dimens.d2.responsive(),
              ),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: BorderSide(color: colors.lineColor, width: 1),
            ),
          ),
        ),
        if (hasError) ...[
          SizedBox(height: Dimens.d6.responsive()),
          Semantics(
            liveRegion: true,
            child: Text(
              errorText!,
              style: AppTextStyles.tiny(color: colors.orangeColor),
            ),
          ),
        ] else if (helperText != null && helperText!.isNotEmpty) ...[
          SizedBox(height: Dimens.d6.responsive()),
          Text(
            helperText!,
            style: AppTextStyles.tiny(color: colors.secondaryTextColor),
          ),
        ],
      ],
    );
  }
}
