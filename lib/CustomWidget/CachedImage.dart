import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CachedImage extends StatelessWidget {
  final String? imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final int? memCacheWidth;
  final int? memCacheHeight;

  const CachedImage({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.memCacheWidth,
    this.memCacheHeight,
  });

  @override
  Widget build(BuildContext context) {
    final int? resolvedCacheWidth = memCacheWidth ??
        (width != null && width!.isFinite
            ? (width! * 2.5).round().clamp(64, 1200)
            : null);
    final int? resolvedCacheHeight = memCacheHeight ??
        (height != null && height!.isFinite
            ? (height! * 2.5).round().clamp(64, 1200)
            : null);

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(0),
      child: CachedNetworkImage(
        imageUrl: imageUrl ?? "",
        height: height,
        width: width,
        fit: fit,
        memCacheWidth: resolvedCacheWidth,
        memCacheHeight: resolvedCacheHeight,

        // ✅ Skeleton Loader instead of progress
        placeholder: (context, url) => Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4), // Thoda square corners
            ),
            height: height,
            width: width,
          ),
        ),

        // ✅ Error image
        errorWidget: (context, url, error) => Container(
          height: height,
          width: width,
          color: Colors.grey.shade300,
          child: const Icon(Icons.broken_image, size: 30, color: Colors.grey),
        ),
      ),
    );
  }
}
