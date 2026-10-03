import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shop_item.dart';
import '../providers/shop_provider.dart';

/// Applies purchased background gradient to screen headers.
class PageBackgroundHeader extends StatelessWidget {
  final Widget child;
  final double height;

  const PageBackgroundHeader({super.key, required this.child, this.height = 200});

  @override
  Widget build(BuildContext context) {
    final shop = context.watch<ShopProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = shop.activeBackgroundId == ShopCatalog.defaultBackgroundId
        ? shop.activeTheme.headerGradient
        : shop.activeBackground.gradient;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: gradient),
            child: Container(color: Colors.white.withValues(alpha: isDark ? 0.04 : 0.25)),
          ),
        ),
        child,
      ],
    );
  }
}
