// lib/widgets/asset_display.dart
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:muhjaaa/utils/app_colors.dart';

/// A widget that displays an asset from its path, automatically choosing
/// between [SvgPicture.asset] for SVGs and [Image.asset] for other formats.
class AssetDisplay extends StatelessWidget {
  final String assetPath;
  final double? height;
  final double? width;
  final BoxFit fit;
  final ColorFilter? colorFilter;

  const AssetDisplay({
    super.key,
    required this.assetPath,
    this.height,
    this.width,
    this.fit = BoxFit.contain,
    this.colorFilter,
  });

  @override
  Widget build(BuildContext context) {
    if (assetPath.endsWith('.svg')) {
      return SvgPicture.asset(
        assetPath,
        height: height,
        width: width,
        fit: fit,
        colorFilter: colorFilter,
        placeholderBuilder: (c) => Container(
          height: height,
          width: width,
          color: AppColors.lightGrey20,
        ),
      );
    } else {
      return Image.asset(
        assetPath,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (c, e, s) => Container(
          height: height,
          width: width,
          color: AppColors.lightGrey20,
          child: const Icon(Icons.broken_image),
        ),
      );
    }
  }
}
