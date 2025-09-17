// widgets/custom_cached_image.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:shimmer_animation/shimmer_animation.dart';
import '../utils/responsive.dart';

class CustomCachedImage extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final double borderRadius;
  final Color shimmerBaseColor;
  final Color errorColor;
  final EdgeInsets? margin;
  final EdgeInsets? padding;

  const CustomCachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius = 8.0,
    this.shimmerBaseColor = Colors.grey,

    this.errorColor = Colors.red,
    this.margin,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      margin: margin,
      padding: padding,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: CachedNetworkImage(
          imageUrl: imageUrl,
          fit: fit,
          placeholder: (context, url) => Shimmer(
            color: shimmerBaseColor,

            child: Container(
              color: Colors.white,
              width: width ?? double.infinity,
              height: height ?? double.infinity,
            ),
          ),
          errorWidget: (context, url, error) => Container(
            color: errorColor.withValues(alpha:0.1),
            child: Center(
              child: Icon(
                Icons.error,
                color: errorColor,
                size: Responsive.fontSize(context, 24),
              ),
            ),
          ),
        ),
      ),
    );
  }
}