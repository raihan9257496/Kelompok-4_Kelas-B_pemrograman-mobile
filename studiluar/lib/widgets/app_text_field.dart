import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_icons.dart';
import '../core/theme/app_text.dart';

/// Label di atas kotak input 52 px (HF/Input).
/// Dengan [onTap] dan [readOnly], kotak ini jadi pemilih (negara, tanggal).
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    this.hint,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.onTap,
    this.suffixIcon,
    this.password = false,
    this.enabled = true,
    this.readOnly = false,
    this.minLines,
    this.maxLines = 1,
    this.maxLength,
  });

  final String label;
  final String? hint;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final IconData? suffixIcon;
  final bool password;
  final bool enabled;
  final bool readOnly;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.password;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: AppText.label.copyWith(color: AppColors.inkMuted)),
        const SizedBox(height: 8),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          onFieldSubmitted: widget.onSubmitted,
          onTap: widget.onTap,
          readOnly: widget.readOnly,
          obscureText: _obscured,
          enabled: widget.enabled,
          autocorrect: !widget.password,
          enableSuggestions: !widget.password,
          minLines: widget.minLines,
          maxLines: widget.password ? 1 : widget.maxLines,
          maxLength: widget.maxLength,
          style: AppText.body,
          decoration: InputDecoration(
            hintText: widget.hint,
            counterText: '',
            suffixIcon: widget.password
                ? IconButton(
                    tooltip: _obscured ? 'Tampilkan password' : 'Sembunyikan password',
                    icon: Icon(
                      _obscured ? AppIcons.eye : AppIcons.eyeOff,
                      size: 20,
                      color: AppColors.inkMuted,
                    ),
                    onPressed: () => setState(() => _obscured = !_obscured),
                  )
                : (widget.suffixIcon == null
                      ? null
                      : Icon(widget.suffixIcon, size: 20, color: AppColors.inkMuted)),
          ),
        ),
      ],
    );
  }
}
