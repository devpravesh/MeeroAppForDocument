import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../fullimageview.dart';

class CachedNetworkImage extends StatelessWidget {
  const CachedNetworkImage({
    super.key,
    required this.filepath,
    this.scale = 20.0,
    this.height = 100,
    this.width = 100,
  });

  final filepath;
  final double scale;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Get.to(() => FullScreenImage(
              imageUrl: filepath ?? "",
            ));
      },
      child: Image.network(
        filepath ?? "",
        height: height,
        width: width,
        scale: scale,
        loadingBuilder: (context, widget, loadingProgress) {
          if (loadingProgress == null) {
            // Image is fully loaded
            return widget;
          } else {
            // Image is still loading
            return Center(
              child: CircularProgressIndicator(
                value: loadingProgress.expectedTotalBytes != null
                    ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                    : null,
              ),
            );
          }
        },
        errorBuilder: (context, error, stackTrace) {
          // Error occurred while loading the image
          return const Icon(
            Icons.error_outline,
            size: 45,
          );
        },
      ),
    );
  }
}

class SafeNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? radius;
  final double? width;
  final double? height;
  final BoxFit fit;

  const SafeNetworkImage({
    super.key,
    required this.imageUrl,
    this.radius,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _placeholder();
    }

    return Image.network(
      imageUrl!,
      fit: fit,
      width: width,
      height: height,
      errorBuilder: (context, error, stackTrace) {
        return _placeholder();
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(child: CircularProgressIndicator());
      },
    );
  }

  Widget _placeholder() {
    return radius != null
        ? CircleAvatar(
            radius: radius,
            backgroundColor: Colors.grey[200],
            child: Icon(Icons.person, size: radius!),
          )
        : Container(
            width: width,
            height: height,
            color: Colors.grey[200],
            child: Icon(Icons.image, size: (width ?? 24) / 2),
          );
  }
}
