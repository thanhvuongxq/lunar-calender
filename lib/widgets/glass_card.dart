import 'dart:ui';
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final bool isDark;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? leftAccentColor;
  final double blurSigma;

  const GlassCard({
    super.key,
    required this.child,
    required this.isDark,
    this.padding,
    this.margin,
    this.borderRadius = 18,
    this.leftAccentColor,
    this.blurSigma = 14,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isDark
        ? const Color(0xFF1A2036).withValues(alpha: 0.56)
        : Colors.white.withValues(alpha: 0.94);
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : Colors.black.withValues(alpha: 0.06);

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isDark
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: isDark ? blurSigma : 0,
            sigmaY: isDark ? blurSigma : 0,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: leftAccentColor != null
                ? IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(width: 4.5, color: leftAccentColor),
                        Expanded(
                          child: Padding(
                            padding: padding ?? const EdgeInsets.all(14),
                            child: child,
                          ),
                        ),
                      ],
                    ),
                  )
                : Padding(
                    padding: padding ?? const EdgeInsets.all(14),
                    child: child,
                  ),
          ),
        ),
      ),
    );
  }
}
