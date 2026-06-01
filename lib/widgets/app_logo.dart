import 'package:flutter/material.dart';
import 'package:chalo_chaly/constants/app_assets.dart';
import 'package:chalo_chaly/constants/app_colors.dart';

/// Reusable App Logo Widget
/// 
/// Usage:
/// ```dart
/// // Simple logo
/// AppLogo(size: 80)
/// 
/// // Logo without background
/// AppLogo(size: 60, withBackground: false)
/// 
/// // Faded logo for empty state
/// AppLogo(size: 100, opacity: 0.3)
/// 
/// // Logo without shadow
/// AppLogo(size: 80, withShadow: false)
/// ```
class AppLogo extends StatelessWidget {
  final double size;
  final bool withBackground;
  final bool withShadow;
  final double opacity;
  final Color? backgroundColor;
  final double? padding;

  const AppLogo({
    Key? key,
    this.size = 80,
    this.withBackground = true,
    this.withShadow = true,
    this.opacity = 1.0,
    this.backgroundColor,
    this.padding,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Widget logo = Image.asset(
      AppAssets.logo,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    // Apply opacity if needed
    if (opacity < 1.0) {
      logo = Opacity(opacity: opacity, child: logo);
    }

    // Add background container if needed
    if (withBackground) {
      logo = Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor ?? AppColors.white,
          boxShadow: withShadow
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 15,
                    spreadRadius: 3,
                  ),
                ]
              : null,
        ),
        padding: EdgeInsets.all(padding ?? size * 0.15),
        child: ClipOval(child: logo),
      );
    }

    return logo;
  }
}

/// Animated App Logo Widget
/// 
/// Usage:
/// ```dart
/// AnimatedAppLogo(
///   size: 120,
///   duration: Duration(seconds: 2),
/// )
/// ```
class AnimatedAppLogo extends StatefulWidget {
  final double size;
  final Duration duration;
  final bool withBackground;
  final bool withShadow;

  const AnimatedAppLogo({
    Key? key,
    this.size = 100,
    this.duration = const Duration(milliseconds: 1500),
    this.withBackground = true,
    this.withShadow = true,
  }) : super(key: key);

  @override
  State<AnimatedAppLogo> createState() => _AnimatedAppLogoState();
}

class _AnimatedAppLogoState extends State<AnimatedAppLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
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
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: AppLogo(
          size: widget.size,
          withBackground: widget.withBackground,
          withShadow: widget.withShadow,
        ),
      ),
    );
  }
}
