import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/constants.dart';

class ViewImageFullScreen extends StatefulWidget {
  final String url;
  final String tag;
  final List? imageList;

  const ViewImageFullScreen({
    super.key,
    required this.url,
    required this.tag,
    this.imageList,
  });

  @override
  State<ViewImageFullScreen> createState() => _ViewImageFullScreenState();
}

class _ViewImageFullScreenState extends State<ViewImageFullScreen> {
  late PageController _pageController;
  int initialIndex = 0;

  @override
  void initState() {
    super.initState();

    // Find initial index of the image in the list
    if (widget.imageList != null) {
      initialIndex = widget.imageList!
          .indexWhere((image) => image.photoFileName == widget.url);
      if (initialIndex == -1) {
        initialIndex = 0; // Default to first image if not found
      }
    }

    _pageController = PageController(initialPage: initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(''),
      backgroundColor: Colors.black,
      body: widget.imageList != null
          ? PageView.builder(
              controller: _pageController,
              itemCount: widget.imageList!.length,
              itemBuilder: (context, index) {
                return Container(
                  height: Get.height,
                  width: Get.width,
                  color: Colors.black,
                  child: GestureDetector(
                    onTap: () => Get.back(),
                    child: Center(
                      child: InteractiveViewer(
                        panEnabled: true, // Allows dragging
                        minScale: 1.0, // Minimum zoom scale
                        maxScale: 5.0, // Maximum zoom scale
                        child: Image.network(
                          '${widget.imageList![index].photoFileName}',
                          width: Get.width,
                          fit: BoxFit.contain,
                          errorBuilder: (BuildContext context, Object error,
                              StackTrace? stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.error,
                                color: Colors.red,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                );
              },
            )
          : Center(
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 1.0,
                maxScale: 5.0,
                child: Image.network(
                  widget.url,
                  width: Get.width,
                  fit: BoxFit.contain,
                  errorBuilder: (BuildContext context, Object error,
                      StackTrace? stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.error,
                        color: Colors.red,
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}

class ViewAndScrollImageInFullScreen extends StatefulWidget {
  final String url;
  final String tag;
  final List<String>? imageList;
  final List<String>? imageTitles; // ✅ New

  const ViewAndScrollImageInFullScreen({
    super.key,
    required this.url,
    required this.tag,
    this.imageList,
    this.imageTitles, // ✅ New
  });

  @override
  State<ViewAndScrollImageInFullScreen> createState() =>
      _ViewAndScrollImageInFullScreenState();
}

class _ViewAndScrollImageInFullScreenState
    extends State<ViewAndScrollImageInFullScreen> {
  late PageController _pageController;
  int initialIndex = 0;
  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    // Find initial index of the image in the list
    if (widget.imageList != null) {
      initialIndex =
          widget.imageList!.indexWhere((image) => image == widget.url);
      if (initialIndex == -1) {
        initialIndex = 0; // Default to first image if not found
      }
      currentIndex = initialIndex;
    }

    _pageController = PageController(initialPage: initialIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: customAppBar(''),
      backgroundColor: Colors.black,
      body: widget.imageList != null
          ? Stack(
              children: [
                PageView.builder(
                  controller: _pageController,
                  itemCount: widget.imageList!.length,
                  onPageChanged: (index) {
                    setState(() => currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return Container(
                      height: Get.height,
                      width: Get.width,
                      color: Colors.black,
                      child: GestureDetector(
                        onTap: () => Get.back(),
                        child: Center(
                          child: InteractiveViewer(
                            panEnabled: true,
                            minScale: 1.0,
                            maxScale: 5.0,
                            child: SizedBox.expand(
                              child: Image.network(
                                widget.imageList![index],
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                // ✅ Title Overlay at Bottom
                if (widget.imageTitles != null &&
                    currentIndex < widget.imageTitles!.length)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        widget.imageTitles![currentIndex],
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : Center(
              child: InteractiveViewer(
                panEnabled: true,
                minScale: 1.0,
                maxScale: 5.0,
                child: Container(
                  width: Get.width,
                  height: Get.height,
                  color: Colors.black,
                  child: Image.network(
                    widget.url,
                    width: Get.width,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
    );
  }
}
