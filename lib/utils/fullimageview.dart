import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:photo_view/photo_view.dart';

class FullScreenImage extends StatelessWidget {
  final String imageUrl;

  const FullScreenImage({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          Navigator.of(context).pop();
        },
        child: Center(
          child: FutureBuilder<void>(
            future: _preloadImage(context),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                // Display a loader or placeholder while the image is loading
                return const CircularProgressIndicator();
              } else if (snapshot.hasError) {
                // Handle error if image fails to load
                return Text('Error loading image'.tr);
              } else {
                // Image has loaded, display it using PhotoView
                return PhotoView(
                  imageProvider: NetworkImage(imageUrl),
                  minScale: PhotoViewComputedScale.contained,
                  maxScale: PhotoViewComputedScale.covered * 2,
                  enableRotation: true,
                );
              }
            },
          ),
        ),
      ),
    );
  }

  Future<void> _preloadImage(BuildContext context) async {
    // Preload the image to ensure it's cached and ready for display
    final image = NetworkImage(imageUrl);
    await precacheImage(image, context);
  }
}
