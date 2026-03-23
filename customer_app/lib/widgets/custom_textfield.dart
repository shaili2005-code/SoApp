// ============================================================
// custom_textfield.dart — Mobile-Native Input Field
// ============================================================
// - 18px border radius, tinted fill
// - Animated focus glow (cyan accent)
// - Proper internal padding for touch targets
// - Password toggle with animated icon
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';

class CustomTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool isPassword;
  final bool isDatePicker;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;
  final Widget? prefixIcon;
  final VoidCallback? onTap;
  final bool readOnly;
  final int maxLines;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.isPassword = false,
    this.isDatePicker = false,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.prefixIcon,
    this.onTap,
    this.readOnly = false,
    this.maxLines = 1,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField>
    with SingleTickerProviderStateMixin {
  bool _obscureText = true;
  bool _isFocused = false;
  late FocusNode _focusNode;
  late AnimationController _animController;
  late Animation<double> _glowAnimation;

  static const _radius = 18.0;
  static const _fillColor = Color(0xFF191B21); // Dark inner shadow / deep metal
  static const _focusFillColor = Color(0xFF222630); // Lighter metal on focus

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);

    _animController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );

    _glowAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
  }

  void _handleFocusChange() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
      if (_isFocused) {
        _animController.forward();
      } else {
        _animController.reverse();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Label — small, muted, above input
        AnimatedDefaultTextStyle(
          duration: AppAnimations.fast,
          style: AppTextStyles.caption.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: _isFocused ? AppColors.accent : AppColors.textMuted,
            letterSpacing: 0.3,
          ),
          child: Text(widget.label),
        ),
        const SizedBox(height: 8),

        // Input with animated glow
        AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_radius),
                border: Border.all(
                  color: _isFocused
                      ? AppColors.primary
                      : AppColors.border.withValues(alpha: 0.5),
                  width: _isFocused ? 1.5 : 1,
                ),
                boxShadow: [
                  if (_isFocused)
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2), // Neon glow
                      blurRadius: 12,
                      spreadRadius: 2,
                    ),
                ],
              ),
              child: child,
            );
          },
          child: TextFormField(
            controller: widget.controller,
            focusNode: _focusNode,
            obscureText: widget.isPassword ? _obscureText : false,
            keyboardType: widget.keyboardType,
            validator: widget.validator,
            textInputAction: widget.textInputAction,
            onTap: widget.onTap,
            readOnly: widget.readOnly || widget.isDatePicker,
            maxLines: widget.maxLines,
            style: AppTextStyles.body.copyWith(
              color: AppColors.textPrimary, // White text
              fontSize: 15,
            ),
            cursorColor: AppColors.primary, // Changed from accent (purple)
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: AppTextStyles.body.copyWith(
                color: AppColors.textMuted,
                fontSize: 15,
              ),
              prefixIcon: widget.prefixIcon,
              filled: true,
              fillColor: _isFocused ? _focusFillColor : _fillColor,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_radius),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_radius),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_radius),
                borderSide: BorderSide(
                  color: AppColors.accent.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_radius),
                borderSide: BorderSide(color: AppColors.error, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(_radius),
                borderSide: BorderSide(color: AppColors.error, width: 1.5),
              ),
              suffixIcon: widget.isPassword
                  ? _buildPasswordToggle()
                  : widget.isDatePicker
                      ? _buildDateIcon()
                      : null,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordToggle() {
    return GestureDetector(
      onTap: () => setState(() => _obscureText = !_obscureText),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: AnimatedSwitcher(
          duration: AppAnimations.fast,
          child: Icon(
            _obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            key: ValueKey(_obscureText),
            color: _isFocused ? AppColors.accent : AppColors.textMuted,
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildDateIcon() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Icon(
        Icons.calendar_today_outlined,
        color: _isFocused ? AppColors.accent : AppColors.textMuted,
        size: 20,
      ),
    );
  }
}
