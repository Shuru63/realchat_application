import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';

/// Button Types
enum ButtonType {
  primary,
  secondary,
  outline,
  text,
  icon,
}

/// Button Sizes
enum ButtonSize {
  small,
  medium,
  large,
}

/// Custom Button Widget
/// Provides consistent button styling throughout the application
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final ButtonType type;
  final ButtonSize size;
  final Widget? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double elevation;
  final TextStyle? textStyle;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.type = ButtonType.primary,
    this.size = ButtonSize.medium,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.elevation = 0,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = !isDisabled && !isLoading && onPressed != null;
    
    return SizedBox(
      width: width ?? _getButtonWidth(),
      height: height ?? _getButtonHeight(),
      child: _buildButton(context, isEnabled),
    );
  }

  Widget _buildButton(BuildContext context, bool isEnabled) {
    switch (type) {
      case ButtonType.primary:
        return _buildElevatedButton(context, isEnabled);
      case ButtonType.secondary:
        return _buildSecondaryButton(context, isEnabled);
      case ButtonType.outline:
        return _buildOutlineButton(context, isEnabled);
      case ButtonType.text:
        return _buildTextButton(context, isEnabled);
      case ButtonType.icon:
        return _buildIconButton(context, isEnabled);
    }
  }

  Widget _buildElevatedButton(BuildContext context, bool isEnabled) {
    return ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.primary,
        foregroundColor: textColor ?? Colors.white,
        disabledBackgroundColor: AppColors.grey.withOpacity(0.3),
        disabledForegroundColor: AppColors.grey,
        elevation: elevation,
        padding: padding ?? _getButtonPadding(),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppDimensions.radiusM),
        ),
        textStyle: textStyle ?? _getTextStyle(context),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildSecondaryButton(BuildContext context, bool isEnabled) {
    return ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.secondary,
        foregroundColor: textColor ?? Colors.white,
        disabledBackgroundColor: AppColors.grey.withOpacity(0.3),
        disabledForegroundColor: AppColors.grey,
        elevation: elevation,
        padding: padding ?? _getButtonPadding(),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppDimensions.radiusM),
        ),
        textStyle: textStyle ?? _getTextStyle(context),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlineButton(BuildContext context, bool isEnabled) {
    return OutlinedButton(
      onPressed: isEnabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primary,
        disabledForegroundColor: AppColors.grey,
        side: BorderSide(
          color: borderColor ?? AppColors.primary,
          width: 1.5,
        ),
        padding: padding ?? _getButtonPadding(),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppDimensions.radiusM),
        ),
        textStyle: textStyle ?? _getTextStyle(context),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildTextButton(BuildContext context, bool isEnabled) {
    return TextButton(
      onPressed: isEnabled ? onPressed : null,
      style: TextButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primary,
        disabledForegroundColor: AppColors.grey,
        padding: padding ?? _getButtonPadding(),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppDimensions.radiusM),
        ),
        textStyle: textStyle ?? _getTextStyle(context),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildIconButton(BuildContext context, bool isEnabled) {
    return IconButton(
      onPressed: isEnabled ? onPressed : null,
      icon: icon ?? const Icon(Icons.touch_app),
      color: textColor ?? AppColors.primary,
      disabledColor: AppColors.grey,
      iconSize: _getIconSize(),
      padding: padding ?? EdgeInsets.all(_getIconPadding()),
      constraints: BoxConstraints(
        minWidth: height ?? _getButtonHeight(),
        minHeight: height ?? _getButtonHeight(),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (isLoading) {
      return SizedBox(
        width: _getLoadingIndicatorSize(),
        height: _getLoadingIndicatorSize(),
        child: CircularProgressIndicator(
          strokeWidth: 2.0,
          valueColor: AlwaysStoppedAnimation<Color>(
            type == ButtonType.outline || type == ButtonType.text
                ? AppColors.primary
                : Colors.white,
          ),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon!,
          if (text.isNotEmpty) ...[
            const SizedBox(width: AppDimensions.spacingS),
            Flexible(child: Text(text)),
          ],
        ],
      );
    }

    return Text(text);
  }

  double _getButtonWidth() {
    switch (size) {
      case ButtonSize.small:
        return AppDimensions.buttonWidthS;
      case ButtonSize.medium:
        return AppDimensions.buttonWidthM;
      case ButtonSize.large:
        return AppDimensions.buttonWidthL;
    }
  }

  double _getButtonHeight() {
    switch (size) {
      case ButtonSize.small:
        return AppDimensions.buttonHeightS;
      case ButtonSize.medium:
        return AppDimensions.buttonHeightM;
      case ButtonSize.large:
        return AppDimensions.buttonHeightL;
    }
  }

  EdgeInsetsGeometry _getButtonPadding() {
    switch (size) {
      case ButtonSize.small:
        return const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingS,
          vertical: AppDimensions.paddingXs,
        );
      case ButtonSize.medium:
        return const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingM,
          vertical: AppDimensions.paddingS,
        );
      case ButtonSize.large:
        return const EdgeInsets.symmetric(
          horizontal: AppDimensions.paddingL,
          vertical: AppDimensions.paddingM,
        );
    }
  }

  TextStyle _getTextStyle(BuildContext context) {
    final baseStyle = Theme.of(context).textTheme.labelLarge ?? const TextStyle();
    
    switch (size) {
      case ButtonSize.small:
        return baseStyle.copyWith(
          fontSize: 14,
          fontWeight: FontWeight.w500,
        );
      case ButtonSize.medium:
        return baseStyle.copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        );
      case ButtonSize.large:
        return baseStyle.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        );
    }
  }

  double _getIconSize() {
    switch (size) {
      case ButtonSize.small:
        return AppDimensions.iconS;
      case ButtonSize.medium:
        return AppDimensions.iconM;
      case ButtonSize.large:
        return AppDimensions.iconL;
    }
  }

  double _getIconPadding() {
    switch (size) {
      case ButtonSize.small:
        return AppDimensions.paddingXs;
      case ButtonSize.medium:
        return AppDimensions.paddingS;
      case ButtonSize.large:
        return AppDimensions.paddingM;
    }
  }

  double _getLoadingIndicatorSize() {
    switch (size) {
      case ButtonSize.small:
        return 16.0;
      case ButtonSize.medium:
        return 20.0;
      case ButtonSize.large:
        return 24.0;
    }
  }
}

/// Floating Action Button with consistent styling
class CustomFloatingActionButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double? elevation;
  final bool mini;

  const CustomFloatingActionButton({
    super.key,
    required this.onPressed,
    required this.child,
    this.tooltip,
    this.backgroundColor,
    this.foregroundColor,
    this.elevation,
    this.mini = false,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: backgroundColor ?? AppColors.primary,
      foregroundColor: foregroundColor ?? Colors.white,
      elevation: elevation ?? AppDimensions.elevationM,
      mini: mini,
      child: child,
    );
  }
}

/// Icon Button with consistent styling
class CustomIconButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final IconData icon;
  final Color? color;
  final Color? backgroundColor;
  final double? size;
  final EdgeInsetsGeometry? padding;
  final String? tooltip;
  final bool showBadge;
  final String? badgeText;

  const CustomIconButton({
    super.key,
    required this.onPressed,
    required this.icon,
    this.color,
    this.backgroundColor,
    this.size,
    this.padding,
    this.tooltip,
    this.showBadge = false,
    this.badgeText,
  });

  @override
  Widget build(BuildContext context) {
    Widget button = IconButton(
      onPressed: onPressed,
      icon: Icon(icon),
      color: color ?? AppColors.textPrimary,
      iconSize: size ?? AppDimensions.iconM,
      padding: padding ?? const EdgeInsets.all(AppDimensions.paddingS),
      tooltip: tooltip,
    );

    if (backgroundColor != null) {
      button = Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
        child: button,
      );
    }

    if (showBadge && badgeText != null) {
      return Badge(
        label: Text(badgeText!),
        child: button,
      );
    }

    return button;
  }
}