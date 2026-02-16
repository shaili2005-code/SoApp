// ============================================================
// custom_textfield.dart - Premium Animated Text Field
// ============================================================
// Enhanced with:
// - Focus glow animation
// - Gradient border on focus
// - Smooth transitions
// - Icon animations
// ============================================================

import 'package:flutter/material.dart';
import 'package:soapp/utils/theme.dart';

/// CustomTextField - Premium styled input field with animations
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
        // Animated label
        AnimatedDefaultTextStyle(
          duration: AppAnimations.fast,
          style: AppTextStyles.caption.copyWith(
            color: _isFocused ? AppColors.primary : AppColors.textSecondary,
          ),
          child: Text(widget.label),
        ),
        const SizedBox(height: 10),
        
        // Text field with glow effect
        AnimatedBuilder(
          animation: _glowAnimation,
          builder: (context, child) {
            return Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                boxShadow: _isFocused ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25 * _glowAnimation.value),
                    blurRadius: 16 * _glowAnimation.value,
                    spreadRadius: 0,
                  ),
                ] : null,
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
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.w400,
            ),
            cursorColor: AppColors.primary,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: widget.prefixIcon,
              filled: true,
              fillColor: AppColors.surfaceAlt.withValues(alpha: 0.6),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.border, width: 1),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.border, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.primary, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.error, width: 1),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: AppColors.error, width: 2),
              ),
              // Password visibility toggle or date picker icon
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
      onTap: () {
        setState(() {
          _obscureText = !_obscureText;
        });
      },
      child: AnimatedContainer(
        duration: AppAnimations.fast,
        padding: const EdgeInsets.all(12),
        child: Icon(
          _obscureText 
              ? Icons.visibility_off_outlined 
              : Icons.visibility_outlined,
          color: _isFocused ? AppColors.primary : AppColors.textSecondary,
          size: 22,
        ),
      ),
    );
  }
  
  Widget _buildDateIcon() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Icon(
        Icons.calendar_today_outlined,
        color: _isFocused ? AppColors.primary : AppColors.textSecondary,
        size: 20,
      ),
    );
  }
}
