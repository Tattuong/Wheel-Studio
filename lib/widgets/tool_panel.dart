import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../providers/shop_provider.dart';

class ToolPanel extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const ToolPanel({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final skin = shop.activeSkin;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (skin.blur > 0) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(skin.borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: skin.blur, sigmaY: skin.blur),
          child: Container(
            width: double.infinity,
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: skin.overlayColor ?? Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(skin.borderRadius),
              border: skin.showBorder
                  ? Border.all(color: Colors.white.withValues(alpha: 0.3))
                  : null,
            ),
            child: child,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(skin.borderRadius),
        border: skin.showBorder
            ? Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.2))
            : null,
        boxShadow: skin.elevation > 0
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.08),
                  blurRadius: skin.elevation * 2,
                  offset: Offset(0, skin.elevation),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}
