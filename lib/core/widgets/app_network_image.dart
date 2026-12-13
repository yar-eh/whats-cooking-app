import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A cached network image with a consistent placeholder and error look.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.fallbackIcon = Icons.restaurant_menu_rounded,
    this.iconSize = 32,
    this.transparentBackground = false,
  });

  final String? url;
  final BoxFit fit;
  final IconData fallbackIcon;
  final double iconSize;

  /// Draw the placeholder and error states without the sand-coloured box, so
  /// pictures with transparent backgrounds sit directly on the page.
  final bool transparentBackground;

  @override
  Widget build(BuildContext context) {
    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) return _box(_icon(fallbackIcon));

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      placeholder: (_, _) => _box(
        const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.2,
            color: AppColors.sagePrimary,
          ),
        ),
      ),
      errorWidget: (_, _, _) => _box(_icon(Icons.broken_image_outlined)),
    );
  }

  Widget _icon(IconData icon) =>
      Icon(icon, color: AppColors.inkSecondary, size: iconSize);

  Widget _box(Widget child) => ColoredBox(
    color: transparentBackground ? Colors.transparent : AppColors.softSand,
    child: Center(child: child),
  );
}
