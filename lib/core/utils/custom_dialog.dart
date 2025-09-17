import 'package:blinkit_clone/data/providers/theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

class CustomDialog {
  final BuildContext context;
  final String? title;
  final String? message;
  final Widget? icon;
  final Color? headerColor;
  final Color? backgroundColor;
  final Gradient? backgroundGradient;
  final List<CustomDialogButton> buttons;
  final bool showWarning;
  final String? warningMessage;
  final bool barrierDismissible;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final bool showHeader;
  final bool showFooter;
  final Widget? customContent;
  final BoxShadow? shadow;
  final bool enableHapticFeedback;

  CustomDialog({
    required this.context,
    this.title,
    this.message,
    this.icon,
    this.headerColor,
    this.backgroundColor,
    this.backgroundGradient,
    required this.buttons,
    this.showWarning = false,
    this.warningMessage,
    this.barrierDismissible = false,
    this.width,
    this.height,
    this.borderRadius,
    this.showHeader = true,
    this.showFooter = true,
    this.customContent,
    this.shadow,
    this.enableHapticFeedback = true,
  });

  Future<T?> show<T>() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final isDarkMode = themeProvider.isDarkMode;

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (BuildContext context) {
        return AnimatedDialog(
          child: Dialog(
            insetAnimationDuration: const Duration(milliseconds: 300),
            insetAnimationCurve: Curves.easeInOut,
            elevation: 24,
            backgroundColor: Colors.transparent,
            child: Container(
              width: width ?? MediaQuery.of(context).size.width * 0.85,
              height: height,
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width * 0.9,
                minWidth: 300,
              ),
              decoration: BoxDecoration(
                gradient: backgroundGradient ??
                    (isDarkMode
                        ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        backgroundColor ?? const Color(0xFF2A2A2A),
                        backgroundColor?.withValues(alpha:0.9) ??
                            const Color(0xFF1A1A1A),
                      ],
                    )
                        : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        backgroundColor ?? const Color(0xFFF5F5F5),
                        backgroundColor?.withValues(alpha:0.9) ??
                            const Color(0xFFE5E5E5),
                      ],
                    )),
                borderRadius: borderRadius ?? BorderRadius.circular(20),
                boxShadow: [
                  shadow ??
                      BoxShadow(
                        color: Colors.black.withValues(alpha:isDarkMode ? 0.5 : 0.2),
                        spreadRadius: 5,
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (showHeader) _buildHeader(isDarkMode),
                  _buildContent(isDarkMode),
                  if (showFooter) _buildFooter(isDarkMode),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: headerColor ??
            (isDarkMode
                ? Colors.black.withValues(alpha:0.2)
                : Colors.grey.withValues(alpha:0.1)),
        borderRadius: BorderRadius.only(
          topLeft: borderRadius?.topLeft ?? const Radius.circular(20),
          topRight: borderRadius?.topRight ?? const Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 12),
          ],
          if (title != null)
            Expanded(
              child: Text(
                title!,
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black87,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (customContent != null)
            customContent!
          else ...[
            if (message != null)
              Text(
                message!,
                style: TextStyle(
                  color: isDarkMode
                      ? Colors.white.withValues(alpha:0.9)
                      : Colors.black87.withValues(alpha:0.8),
                  fontSize: 16,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            if (showWarning) _buildWarning(isDarkMode),
          ],
        ],
      ),
    );
  }

  Widget _buildWarning(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDarkMode
              ? Colors.red.withValues(alpha:0.1)
              : Colors.red.withValues(alpha:0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.red.withValues(alpha:0.3),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange[300],
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                warningMessage ?? "Warning: This action cannot be undone",
                style: TextStyle(
                  color: Colors.orange[700],
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDarkMode
            ? Colors.black.withValues(alpha:0.1)
            : Colors.grey.withValues(alpha:0.05),
        borderRadius: BorderRadius.only(
          bottomLeft: borderRadius?.bottomLeft ?? const Radius.circular(20),
          bottomRight: borderRadius?.bottomRight ?? const Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: buttons.length == 1
            ? MainAxisAlignment.center
            : MainAxisAlignment.end,
        children: buttons
            .map(
              (button) => Padding(
            padding: const EdgeInsets.only(left: 12),
            child: TextButton(
              onPressed: () {
                if (enableHapticFeedback) {
                  HapticFeedback.lightImpact();
                }
                button.onPressed();
              },
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: button.borderColor != null
                      ? BorderSide(
                    color: button.borderColor!,
                    width: 1,
                  )
                      : BorderSide.none,
                ),
                backgroundColor: button.backgroundColor ??
                    (isDarkMode
                        ? Colors.grey[800]
                        : Colors.grey[200]),
              ),
              child: Text(
                button.text,
                style: TextStyle(
                  color: button.textColor ??
                      (isDarkMode ? Colors.white : Colors.black87),
                  fontWeight: button.isBold ? FontWeight.bold : null,
                ),
              ),
            ),
          ),
        )
            .toList(),
      ),
    );
  }
}

class CustomDialogButton {
  final String text;
  final VoidCallback onPressed;
  final Color? textColor;
  final Color? backgroundColor;
  final Color? borderColor;
  final bool isBold;

  CustomDialogButton({
    required this.text,
    required this.onPressed,
    this.textColor,
    this.backgroundColor,
    this.borderColor,
    this.isBold = false,
  });
}

class AnimatedDialog extends StatefulWidget {
  final Widget child;

  const AnimatedDialog({Key? key, required this.child}) : super(key: key);

  @override
  State<AnimatedDialog> createState() => _AnimatedDialogState();
}

class _AnimatedDialogState extends State<AnimatedDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutBack,
      ),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: widget.child,
    );
  }
}




///Example
///CustomDialog(
//   context: context,
//   title: "Confirm Action",
//   message: "Are you sure you want to proceed with this action?",
//   buttons: [
//     CustomDialogButton(
//       text: "Cancel",
//       onPressed: () => Navigator.pop(context, false),
//       textColor: Colors.white,
//       backgroundColor: Colors.grey[800]!.withValues(alpha:0.5),
//     ),
//     CustomDialogButton(
//       text: "Confirm",
//       onPressed: () => Navigator.pop(context, true),
//       textColor: Colors.white,
//       backgroundColor: Colors.blue,
//       isBold: true,
//     ),
//   ],
// ).show<bool>();

///Example 2
///CustomDialog(
//   context: context,
//   title: "Delete Item",
//   message: "This will permanently delete the selected item.",
//   icon: Icon(Icons.delete, color: Colors.red, size: 28),
//   showWarning: true,
//   warningMessage: "This action cannot be undone!",
//   buttons: [
//     CustomDialogButton(
//       text: "Cancel",
//       onPressed: () => Navigator.pop(context),
//     ),
//     CustomDialogButton(
//       text: "Delete",
//       onPressed: () => Navigator.pop(context, true),
//       textColor: Colors.red,
//       borderColor: Colors.red.withValues(alpha:0.5),
//       isBold: true,
//     ),
//   ],
// ).show<bool>();

///Example 3
///
/// CustomDialog(
//   context: context,
//   title: "Custom Content",
//   customContent: Column(
//     children: [
//       FlutterLogo(size: 100),
//       SizedBox(height: 20),
//       Text("This is completely custom content",
//         style: TextStyle(color: Colors.white)),
//     ],
//   ),
//   buttons: [
//     CustomDialogButton(
//       text: "Close",
//       onPressed: () => Navigator.pop(context),
//     ),
//   ],
// ).show();

///Example 4
///CustomDialog(
//   context: context,
//   title: "Advanced Settings",
//   message: "Configure your preferences below:",
//   headerColor: Colors.deepPurple.withValues(alpha:0.3),
//   backgroundGradient: LinearGradient(
//     colors: [Colors.deepPurple[800]!, Colors.indigo[900]!],
//   ),
//   borderRadius: BorderRadius.circular(30),
//   width: 400,
//   buttons: [
//     CustomDialogButton(
//       text: "Reset",
//       onPressed: () => Navigator.pop(context, 'reset'),
//       textColor: Colors.orange,
//     ),
//     CustomDialogButton(
//       text: "Save",
//       onPressed: () => Navigator.pop(context, 'save'),
//       textColor: Colors.white,
//       backgroundColor: Colors.green,
//       isBold: true,
//     ),
//   ],
// ).show<String>();