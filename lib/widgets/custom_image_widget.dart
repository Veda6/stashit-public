import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../core/app_export.dart'; // Or wherever your AppTheme/CustomIconWidget are

class CustomImageWidget extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final Alignment alignment;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final BoxShape shape;
  final BorderRadius? borderRadius;

  const CustomImageWidget({
    Key? key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.onTap,
    this.padding = EdgeInsets.zero,
    this.shape = BoxShape.rectangle,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Determine the container decoration for shapes
    BoxDecoration decoration = BoxDecoration(
      shape: shape,
      borderRadius: shape == BoxShape.rectangle ? borderRadius : null,
    );

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,

      // --- Loading Placeholder ---
      placeholder: (context, url) => Container(
        width: width,
        height: height,
        decoration: decoration.copyWith(
          color: AppTheme.lightTheme.colorScheme.surfaceVariant,
        ),
        child: Center(
          child: CircularProgressIndicator(
            color: AppTheme.lightTheme.colorScheme.primary,
            strokeWidth: 2.0,
          ),
        ),
      ),

      // --- Error Widget (This fixes your 404 crash) ---
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        decoration: decoration.copyWith(
          color: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.5),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: 'broken_image', // Make sure this icon exists
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24.sp,
          ),
        ),
      ),

      // --- Image Builder (applies shape/border) ---
      imageBuilder: (context, imageProvider) => Container(
        width: width,
        height: height,
        decoration: decoration.copyWith(
          image: DecorationImage(
            image: imageProvider,
            fit: fit,
          ),
        ),
      ),
    );
  }
}
