import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CachedImage extends StatelessWidget {
  final String? imageUrl;
  final double? height;
  final double? width;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  const CachedImage({
    Key? key,
    required this.imageUrl,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.borderRadius,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.circular(0),
      child: CachedNetworkImage(
        imageUrl: imageUrl ?? "",
        height: height,
        width: width,
        fit: fit,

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
