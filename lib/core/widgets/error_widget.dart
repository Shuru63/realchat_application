import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../constants/app_strings.dart';
import 'custom_button.dart';

/// Error Widget Types
enum ErrorType {
  network,
  server,
  notFound,
  permission,
  generic,
}

/// Custom Error Widget
/// Provides consistent error display throughout the application
class CustomErrorWidget extends StatelessWidget {
  final ErrorType type;
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onRetry;
  final Widget? icon;
  final bool showRetryButton;
  final EdgeInsetsGeometry? padding;

  const CustomErrorWidget({
    super.key,
    this.type = ErrorType.generic,
    this.title,
    this.message,
    this.buttonText,
    this.onRetry,
    this.icon,
    this.showRetryButton = true,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildIcon(context),
          const SizedBox(height: AppDimensions.spacingL),
          _buildTitle(context),
          const SizedBox(height: AppDimensions.spacingM),
          _buildMessage(context),
          if (showRetryButton && onRetry != null) ...[
            const SizedBox(height: AppDimensions.spacingL),
            _buildRetryButton(),
          ],
        ],
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    if (icon != null) {
      return icon!;
    }

    IconData iconData;
    Color iconColor;

    switch (type) {
      case ErrorType.network:
        iconData = Icons.wifi_off;
        iconColor = AppColors.warning;
        break;
      case ErrorType.server:
        iconData = Icons.error_outline;
        iconColor = AppColors.error;
        break;
      case ErrorType.notFound:
        iconData = Icons.search_off;
        iconColor = AppColors.grey;
        break;
      case ErrorType.permission:
        iconData = Icons.lock_outline;
        iconColor = AppColors.warning;
        break;
      case ErrorType.generic:
      default:
        iconData = Icons.error_outline;
        iconColor = AppColors.error;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppDimensions.paddingL),
      decoration: BoxDecoration(
        color: iconColor.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        iconData,
        size: AppDimensions.iconXl,
        color: iconColor,
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    String titleText;

    if (title != null) {
      titleText = title!;
    } else {
      switch (type) {
        case ErrorType.network:
          titleText = 'Connection Error';
          break;
        case ErrorType.server:
          titleText = 'Server Error';
          break;
        case ErrorType.notFound:
          titleText = 'Not Found';
          break;
        case ErrorType.permission:
          titleText = 'Permission Required';
          break;
        case ErrorType.generic:
        default:
          titleText = 'Something went wrong';
          break;
      }
    }

    return Text(
      titleText,
      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: AppColors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildMessage(BuildContext context) {
    String messageText;

    if (message != null) {
      messageText = message!;
    } else {
      switch (type) {
        case ErrorType.network:
          messageText = AppStrings.errorNetwork;
          break;
        case ErrorType.server:
          messageText = 'Our servers are experiencing issues. Please try again later.';
          break;
        case ErrorType.notFound:
          messageText = 'The requested content could not be found.';
          break;
        case ErrorType.permission:
          messageText = AppStrings.errorPermission;
          break;
        case ErrorType.generic:
        default:
          messageText = AppStrings.errorGeneric;
          break;
      }
    }

    return Text(
      messageText,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        color: AppColors.textSecondary,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildRetryButton() {
    return CustomButton(
      text: buttonText ?? 'Try Again',
      onPressed: onRetry,
      type: ButtonType.primary,
      size: ButtonSize.medium,
      width: 200,
    );
  }
}

/// Inline Error Widget (for forms and smaller spaces)
class InlineErrorWidget extends StatelessWidget {
  final String message;
  final Color? backgroundColor;
  final Color? textColor;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Widget? icon;

  const InlineErrorWidget({
    super.key,
    required this.message,
    this.backgroundColor,
    this.textColor,
    this.padding,
    this.borderRadius,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(AppDimensions.paddingM),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.error.withOpacity(0.1),
        borderRadius: borderRadius ?? BorderRadius.circular(AppDimensions.radiusS),
        border: Border.all(
          color: AppColors.error.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          icon ?? Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: AppDimensions.iconS,
          ),
          const SizedBox(width: AppDimensions.spacingS),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: textColor ?? AppColors.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty State Widget
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String message;
  final String? buttonText;
  final VoidCallback? onButtonPressed;
  final Widget? icon;
  final EdgeInsetsGeometry? padding;

  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.message,
    this.buttonText,
    this.onButtonPressed,
    this.icon,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding ?? const EdgeInsets.all(AppDimensions.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(height: AppDimensions.spacingL),
          ],
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimensions.spacingM),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          if (buttonText != null && onButtonPressed != null) ...[
            const SizedBox(height: AppDimensions.spacingL),
            CustomButton(
              text: buttonText!,
              onPressed: onButtonPressed,
              type: ButtonType.primary,
              size: ButtonSize.medium,
            ),
          ],
        ],
      ),
    );
  }
}

/// Network Error Widget
class NetworkErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? message;

  const NetworkErrorWidget({
    super.key,
    this.onRetry,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      type: ErrorType.network,
      title: 'No Internet Connection',
      message: message ?? 'Please check your internet connection and try again.',
      buttonText: 'Retry',
      onRetry: onRetry,
      icon: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        decoration: BoxDecoration(
          color: AppColors.warning.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.wifi_off,
          size: AppDimensions.iconXl,
          color: AppColors.warning,
        ),
      ),
    );
  }
}

/// Server Error Widget
class ServerErrorWidget extends StatelessWidget {
  final VoidCallback? onRetry;
  final String? message;

  const ServerErrorWidget({
    super.key,
    this.onRetry,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      type: ErrorType.server,
      title: 'Server Error',
      message: message ?? 'Our servers are currently experiencing issues. Please try again later.',
      buttonText: 'Retry',
      onRetry: onRetry,
      icon: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.cloud_off,
          size: AppDimensions.iconXl,
          color: AppColors.error,
        ),
      ),
    );
  }
}

/// Not Found Widget
class NotFoundWidget extends StatelessWidget {
  final String? title;
  final String? message;
  final String? buttonText;
  final VoidCallback? onButtonPressed;

  const NotFoundWidget({
    super.key,
    this.title,
    this.message,
    this.buttonText,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CustomErrorWidget(
      type: ErrorType.notFound,
      title: title ?? 'Nothing Found',
      message: message ?? 'We couldn\'t find what you\'re looking for.',
      buttonText: buttonText ?? 'Go Back',
      onRetry: onButtonPressed,
      showRetryButton: onButtonPressed != null,
      icon: Container(
        padding: const EdgeInsets.all(AppDimensions.paddingL),
        decoration: BoxDecoration(
          color: AppColors.grey.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.search_off,
          size: AppDimensions.iconXl,
          color: AppColors.grey,
        ),
      ),
    );
  }
}

/// Error Snackbar
class ErrorSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.white,
              size: AppDimensions.iconS,
            ),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.error,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onActionPressed ?? () {},
              )
            : null,
      ),
    );
  }
}

/// Success Snackbar
class SuccessSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
              size: AppDimensions.iconS,
            ),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.success,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onActionPressed ?? () {},
              )
            : null,
      ),
    );
  }
}

/// Warning Snackbar
class WarningSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    String? actionLabel,
    VoidCallback? onActionPressed,
    Duration duration = const Duration(seconds: 4),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.warning_outlined,
              color: Colors.white,
              size: AppDimensions.iconS,
            ),
            const SizedBox(width: AppDimensions.spacingS),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.warning,
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusS),
        ),
        action: actionLabel != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: Colors.white,
                onPressed: onActionPressed ?? () {},
              )
            : null,
      ),
    );
  }
}

/// Error Dialog
class ErrorDialog {
  static Future<void> show(
    BuildContext context, {
    required String title,
    required String message,
    String? buttonText,
    VoidCallback? onButtonPressed,
  }) {
    return showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              const Icon(
                Icons.error_outline,
                color: AppColors.error,
                size: AppDimensions.iconM,
              ),
              const SizedBox(width: AppDimensions.spacingS),
              Expanded(child: Text(title)),
            ],
          ),
          content: Text(message),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusM),
          ),
          actions: [
            TextButton(
              onPressed: onButtonPressed ?? () => Navigator.of(context).pop(),
              child: Text(buttonText ?? 'OK'),
            ),
          ],
        );
      },
    );
  }
}