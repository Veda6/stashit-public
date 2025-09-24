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
    BoxDecoration decoration = BoxDecoration(
      shape: shape,
      borderRadius: shape == BoxShape.rectangle ? borderRadius : null,
    );

    // Check for empty imageUrl and show fallback
    if (imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        decoration: decoration.copyWith(
          color: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.5),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: 'broken_image',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24.sp,
          ),
        ),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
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
      errorWidget: (context, url, error) => Container(
        width: width,
        height: height,
        decoration: decoration.copyWith(
          color: AppTheme.lightTheme.colorScheme.surfaceVariant.withOpacity(0.5),
        ),
        child: Center(
          child: CustomIconWidget(
            iconName: 'broken_image',
            color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            size: 24.sp,
          ),
        ),
      ),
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
