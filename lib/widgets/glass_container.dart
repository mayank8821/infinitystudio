import 'dart:ui';
import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final Color color;
  final BoxBorder? border;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Gradient? gradient;
  final bool useBlur;

  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 10,
    this.opacity = 0.2,
    this.color = Colors.black,
    this.border,
    this.borderRadius,
    this.padding,
    this.margin,
    this.gradient,
    this.useBlur = false, // Default false for high-refresh performance
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: borderRadius ?? BorderRadius.circular(16),
      side: border?.top ?? BorderSide(color: Colors.white.withOpacity(0.08), width: 1),
    );

    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color.withOpacity(opacity),
        gradient: gradient,
      ),
      child: child,
    );

    if (useBlur) {
      content = ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: content,
        ),
      );
    }

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        border: border ?? Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
      ),
      child: content,
    );
  }
}
