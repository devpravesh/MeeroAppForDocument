import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utils/constants.dart';


class ViewDiseasePestImages extends StatefulWidget {
  final String url;
  final String tag;
  final List? imageList;

  const ViewDiseasePestImages({
    super.key,
    required this.url,
    required this.tag,
    this.imageList,
  });

  @override
  State<ViewDiseasePestImages> createState() => _ViewDiseasePestImagesState();
}

class _ViewDiseasePestImagesState extends State<ViewDiseasePestImages> {
  late PageController _pageController;
  int initialIndex = 0;

  @override
  void initState() {
    super.initState();

    // Find initial index of the image in the list
    if (widget.imageList != null) {
      initialIndex =
          widget.imageList!.indexWhere((image) => image.filePath == widget.url);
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
                          '${widget.imageList![index].filePath}',
                          width: Get.width,
                          //  height: Get.height,
                          fit: BoxFit.contain,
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
                // alignment: Alignment.center,
                child: Container(
                  width: Get.width,
                  height: Get.height,
                  color: Colors.black,
                  child: Image.network(
                    widget.url,
                    width: Get.width,
                    fit: BoxFit.contain,

                    // alignment: Alignment.center,
                  ),
                ),
              ),
            ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';

// import '../../Farmer/Model/crop_variety_model.dart';
// import '../../Utils/custom_widget.dart';
// // import '../../Model/OtherFileModel.dart'; // Replace with actual path

// class ViewDiseasePestImages extends StatefulWidget {
//   final String url;
//   final String tag;
//   final List<OthwerFileModel>? imageList;

//   const ViewDiseasePestImages({
//     super.key,
//     required this.url,
//     required this.tag,
//     this.imageList,
//   });

//   @override
//   State<ViewDiseasePestImages> createState() => _ViewDiseasePestImagesState();
// }

// class _ViewDiseasePestImagesState extends State<ViewDiseasePestImages> {
//   late PageController _pageController;
//   int initialIndex = 0;

//   @override
//   void initState() {
//     super.initState();

//     if (widget.imageList != null) {
//       initialIndex = widget.imageList!
//           .indexWhere((image) => image.filePath == widget.url);
//       if (initialIndex == -1) {
//         initialIndex = 0;
//       }
//     }

//     _pageController = PageController(initialPage: initialIndex);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: customAppBar(''),
//       backgroundColor: Colors.black,
//       body: widget.imageList != null
//           ? PageView.builder(
//               controller: _pageController,
//               itemCount: widget.imageList!.length,
//               itemBuilder: (context, index) {
//                 final filePath = widget.imageList![index].filePath;
//                 return Container(
//                   height: Get.height,
//                   width: Get.width,
//                   color: Colors.black,
//                   child: GestureDetector(
//                     onTap: () => Get.back(),
//                     child: Center(
//                       child: InteractiveViewer(
//                         panEnabled: true,
//                         minScale: 1.0,
//                         maxScale: 5.0,
//                         child: Image.network(
//                           filePath ?? '',
//                           width: Get.width,
//                           fit: BoxFit.contain,
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             )
//           : Center(
//               child: InteractiveViewer(
//                 panEnabled: true,
//                 minScale: 1.0,
//                 maxScale: 5.0,
//                 child: Container(
//                   width: Get.width,
//                   height: Get.height,
//                   color: Colors.black,
//                   child: Image.network(
//                     widget.url,
//                     width: Get.width,
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }
