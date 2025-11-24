// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:meerolink/utils/fullimageview.dart';

// import '../colors.dart';
// import '../constants.dart';

// class ImagePickerWidget extends StatefulWidget {
//   ImagePickerWidget({
//     super.key,
//     required this.title,
//     required this.image,
//     required this.onImagePicked,
//     this.isNetworkImage = false,
//     this.networkImgUrl,
//     this.maxImageSize = 5 * 1024 * 1024, // Default max size is 5MB
//     this.showCameraButton = false, // 👈 optional camera button
//   });

//   final String title;
//   final Function(File?) onImagePicked;
//   final int maxImageSize;
//   final bool isNetworkImage;
//   final String? networkImgUrl;
//   final bool showCameraButton;
//   File? image;

//   @override
//   State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
// }

// class _ImagePickerWidgetState extends State<ImagePickerWidget> {
//   final ImagePicker _picker = ImagePicker();

//   @override
//   Widget build(BuildContext context) {
//     final double buttonWidth = Get.width * 0.4; // same width for both buttons

//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // 🔹 Title
//           Padding(
//             padding: const EdgeInsets.only(left: 10),
//             child: Text(
//               widget.title,
//               style: const TextStyle(fontWeight: formlabelfontweight),
//             ),
//           ),
//           const SizedBox(height: 10),

//           // 🔹 Row layout
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // 🖼️ Image preview (left)
//               widget.image != null
//                   ? Image.file(
//                       widget.image!,
//                       height: 100,
//                       width: 120,
//                       fit: BoxFit.cover,
//                     )
//                   : widget.isNetworkImage
//                       ? InkWell(
//                           onTap: () {
//                             Get.to(() => FullScreenImage(
//                                 imageUrl: widget.networkImgUrl!));
//                           },
//                           child: Image.network(
//                             widget.networkImgUrl!,
//                             height: 100,
//                             width: 120,
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return const SizedBox(
//                                 height: 100,
//                                 width: 120,
//                                 child: Center(
//                                   child: Icon(Icons.error, color: Colors.red),
//                                 ),
//                               );
//                             },
//                           ),
//                         )
//                       : Container(
//                           height: 100,
//                           width: 120,
//                           color: Colors.grey[200],
//                           child: const Icon(Icons.image, size: 60),
//                         ),

//               // 🔹 Buttons (right, aligned to end)
//               Expanded(
//                 child: Align(
//                   alignment: Alignment.centerRight,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       SizedBox(
//                         width: buttonWidth,
//                         child: ElevatedButton.icon(
//                           onPressed: () => _pickImage(ImageSource.gallery),
//                           icon: const Icon(Icons.photo_library, size: 18),
//                           label: Text(
//                             'Upload Image'.tr,
//                             style: const TextStyle(
//                                 fontSize: 14, color: Colors.white),
//                           ),
//                           style: ElevatedButton.styleFrom(
//                             foregroundColor: Colors.white,
//                             backgroundColor: MLColors.blue,
//                             elevation: 3,
//                             padding: const EdgeInsets.symmetric(vertical: 12),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                           ),
//                         ),
//                       ),
//                       if (widget.showCameraButton) ...[
//                         const SizedBox(height: 8),
//                         SizedBox(
//                           width: buttonWidth,
//                           child: ElevatedButton.icon(
//                             onPressed: () => _pickImage(ImageSource.camera),
//                             icon: const Icon(Icons.camera_alt, size: 18),
//                             label: Text(
//                               'Camera'.tr,
//                               style: const TextStyle(
//                                   fontSize: 14, color: Colors.white),
//                             ),
//                             style: ElevatedButton.styleFrom(
//                               foregroundColor: Colors.white,
//                               backgroundColor: Colors.green,
//                               elevation: 3,
//                               padding: const EdgeInsets.symmetric(vertical: 12),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(10),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Future<void> _pickImage(ImageSource source) async {
//     final pickedImage = await _picker.pickImage(source: source);
//     if (pickedImage != null) {
//       final imageFile = File(pickedImage.path);
//       if (imageFile.lengthSync() <= widget.maxImageSize) {
//         widget.onImagePicked(imageFile);
//       } else {
//         Get.dialog(
//           AlertDialog(
//             title: Text('Image Size Limit Exceeded'.tr),
//             content: Text(
//                 '${'The selected image size exceeds the limit. Image size should be'.tr} ${widget.maxImageSize / (1024 * 1024)} MB'),
//             actions: [
//               ElevatedButton(
//                 onPressed: () => Get.back(),
//                 child: Text('OK'.tr),
//               ),
//             ],
//           ),
//         );
//       }
//     }
//   }
// }

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:meerolink/utils/fullimageview.dart';

import '../colors.dart';
import '../constants.dart';

class ImagePickerWidget extends StatefulWidget {
  ImagePickerWidget({
    super.key,
    required this.title,
    required this.image,
    required this.onImagePicked,
    this.isNetworkImage = false,
    this.networkImgUrl,
    this.maxImageSize = 5 * 1024 * 1024, // 5MB limit
    this.showCameraButton = false,
    this.isRequired = false, // 👈 NEW optional parameter (default false)
  });

  final String title;
  final Function(File?) onImagePicked;
  final int maxImageSize;
  final bool isNetworkImage;
  final String? networkImgUrl;
  final bool showCameraButton;
  final bool isRequired; // 👈 Required flag
  File? image;

  @override
  State<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends State<ImagePickerWidget> {
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    final double buttonWidth = Get.width * 0.4;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔹 Title + Required Star
          Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Row(
              children: [
                Text(
                  widget.title,
                  style: const TextStyle(fontWeight: formlabelfontweight),
                ),

                // 🔥 Show red star only when required
                if (widget.isRequired) ...[
                  const SizedBox(width: 4),
                  const Text(
                    "*",
                    style: TextStyle(color: Colors.red, fontSize: 18),
                  ),
                ]
              ],
            ),
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 🔹 IMAGE VIEW (Left)
              _buildImagePreview(),

              // 🔹 BUTTONS (Right)
              Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      // Gallery Button
                      SizedBox(
                        width: buttonWidth,
                        child: ElevatedButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(
                            Icons.photo_library,
                            size: 18,
                            color: MLColors.whiteColor,
                          ),
                          label: Text(
                            'Upload Image'.tr,
                            style: const TextStyle(
                                fontSize: 14, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: MLColors.blue,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),

                      if (widget.showCameraButton) ...[
                        const SizedBox(height: 8),

                        // Camera Button
                        SizedBox(
                          width: buttonWidth,
                          child: ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: MLColors.whiteColor,
                            ),
                            label: Text(
                              'Camera'.tr,
                              style: const TextStyle(
                                  fontSize: 14, color: Colors.white),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  // 🔹 IMAGE DISPLAY LOGIC
  Widget _buildImagePreview() {
    if (widget.image != null) {
      return Image.file(
        widget.image!,
        height: 100,
        width: 120,
        fit: BoxFit.cover,
      );
    }

    if (widget.isNetworkImage && widget.networkImgUrl != null) {
      return InkWell(
        onTap: () {
          Get.to(() => FullScreenImage(imageUrl: widget.networkImgUrl!));
        },
        child: Image.network(
          widget.networkImgUrl!,
          height: 100,
          width: 120,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return const SizedBox(
              height: 100,
              width: 120,
              child: Center(child: Icon(Icons.error, color: Colors.red)),
            );
          },
        ),
      );
    }

    return Container(
      height: 100,
      width: 120,
      color: Colors.grey[200],
      child: const Icon(Icons.image, size: 60),
    );
  }

  // 🔹 Image Picker
  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return;

    final file = File(picked.path);

    if (file.lengthSync() > widget.maxImageSize) {
      Get.dialog(
        AlertDialog(
          title: Text('Image Size Limit Exceeded'.tr),
          content: Text(
            '${'The selected image exceeds the size limit of'.tr} '
            '${widget.maxImageSize / (1024 * 1024)} MB',
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Get.back(),
              child: Text('OK'.tr),
            ),
          ],
        ),
      );
      return;
    }

    widget.onImagePicked(file);
  }
}
