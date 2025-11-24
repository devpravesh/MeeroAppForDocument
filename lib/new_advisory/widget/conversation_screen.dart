import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/new_advisory/controller/advisory_details_controller.dart';
import 'package:meerolink/new_advisory/model/advisory_details.dart' as adm;

import '../view/view_image_full_screen.dart';

class MessageBubble extends StatelessWidget {
  final String senderType;
  final String message;
  adm.Response response;
  // final List<String>? imageUrls;
  int index;
  MessageBubble(
      {super.key,
      required this.senderType,
      //  required this.imageUrls,
      required this.index,
      required this.message,
      required this.response});

  @override
  Widget build(BuildContext context) {
    bool isAgronomist = senderType == "Response By Agronomist";
    //  debugPrint('${response.responsePhotos![0].photoFileName}');
    return Column(
      crossAxisAlignment:
          isAgronomist ? CrossAxisAlignment.start : CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 10,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isAgronomist ? "agronomist".tr : "you".tr,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isAgronomist ? Colors.blue : Colors.green,
              ),
            ),
            Text(response.responseDateLang ?? ''),
          ],
        ),
        PhysicalShape(
          color: isAgronomist ? Colors.blue.shade100 : Colors.green.shade100,
          clipper: ChatBubbleClipper(
              type: isAgronomist
                  ? BubbleType.receiverBubble
                  : BubbleType.sendBubble),
          child: Container(
            width: Get.width,
            //* 0.75,
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(10),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(message),
                if (response.responsePhotos!.isNotEmpty)
                  const SizedBox(height: 10),
                if (response.responsePhotos!.isNotEmpty)
                  NetworkImageWidget(
                    imageUrls: response.responsePhotos,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class AudioMessageBubble extends StatelessWidget {
  final String senderType;
  final response;
  int index;
  final List<String>? imageUrls;

  AudioMessageBubble(
      {super.key,
      required this.senderType,
      required this.response,
      this.imageUrls,
      required this.index});

  var controller = Get.find<AdvisoryDetailsController>();

  @override
  Widget build(BuildContext context) {
    debugPrint('$response');
    bool isAgronomist = senderType == "Response By Agronomist";

    return Column(
      crossAxisAlignment:
          isAgronomist ? CrossAxisAlignment.start : CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isAgronomist ? "agronomist".tr : "you".tr,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isAgronomist ? Colors.blue : Colors.green,
              ),
            ),
            Text(response.responseDateLang ?? ''),
          ],
        ),
        PhysicalShape(
          color: isAgronomist ? Colors.blue.shade100 : Colors.green.shade100,
          clipper: ChatBubbleClipper(
              type: isAgronomist
                  ? BubbleType.receiverBubble
                  : BubbleType.sendBubble),
          child: Container(
            width: Get.width,
            //* 0.75,
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(10),
            // decoration: BoxDecoration(
            //   color: isAgronomist ? Colors.blue[50] : Colors.green[50],
            //   border:
            //       Border.all(color: isAgronomist ? Colors.blue : Colors.green),
            //   borderRadius: BorderRadius.circular(10),
            // ),
            child: Obx(() => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                            icon: controller.isOnlineAudioRecordingPlaying
                                            .value ==
                                        true &&
                                    index == controller.selectedIndex
                                ? const Icon(Icons.pause_circle,
                                    color: Colors.green, size: 30)
                                : const Icon(Icons.play_circle,
                                    color: Colors.green, size: 30),
                            onPressed: () {
                              debugPrint("${response.audioFileName}");
                              controller.selectedIndex = index;
                              if (controller
                                  .isOnlineAudioRecordingPlaying.value) {
                                controller.pauseOnlineAudioRecording();
                              } else {
                                controller.playOnlineAudio(
                                    index, response.audioFileName);
                              }
                            }),
                        Expanded(
                          child: Text(
                            'playRecording'.tr,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    if (response.responsePhotos.isNotEmpty)
                      const SizedBox(height: 10),
                    if (response.responsePhotos.isNotEmpty)
                      NetworkImageWidget(
                        imageUrls: response.responsePhotos,
                      ),
                  ],
                )),
          ),
        ),
      ],
    );
  }
}

class NetworkImageWidget extends StatelessWidget {
  var imageUrls;

  NetworkImageWidget({
    super.key,
    required this.imageUrls,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // Adjust number of columns
          crossAxisSpacing: 0,
          mainAxisSpacing: 0),
      itemCount: imageUrls.length,
      itemBuilder: (BuildContext context, int index) {
        return Container(
            // height: Get.height * 0.15,
            // width: Get.width * 0.5,
            // padding: const EdgeInsets.all(20),
            child: GestureDetector(
          onTap: () => Get.to(() => ViewImageFullScreen(
                tag: 'advisoryDetailsImage$index',
                url: imageUrls[index].photoFileName,
                imageList: imageUrls,
              )),

          //  Get.to(() =>

          // ViewImageInFullScreen(
          //       tag: 'advisoryDetailsImage$index',
          //       url: imageUrls[index].photoFileName,
          //     )),

          child: Image.network(
            imageUrls[index].photoFileName,
            errorBuilder:
                (BuildContext context, Object error, StackTrace? stackTrace) {
              return const Center(
                child: Icon(
                  Icons.error,
                  color: Colors.red,
                ),
              );
            },
          ),
        ));
      },
    );
  }
}

class ChatBubbleClipper extends CustomClipper<Path> {
  ///The values assigned to the clipper types [BubbleType.sendBubble] and
  ///[BubbleType.receiverBubble] are distinct.
  final BubbleType? type;

  ///The radius, which creates the curved appearance of the chat widget,
  ///has a default value of 10.
  final double radius;

  /// The "nip" creates the curved shape of the chat widget
  /// and has a default nipSize of 8.
  final double nipSize;

  /// The "nip" shapes the curve of the chat widget, and the
  /// width ratio is controlled by this property, which has a default value of 2.
  final double sizeRatio;

  ChatBubbleClipper(
      {this.type, this.radius = 10, this.nipSize = 8, this.sizeRatio = 2});

  @override
  Path getClip(Size size) {
    var path = Path();

    if (type == BubbleType.sendBubble) {
      path.lineTo(size.width - radius - nipSize, 0);
      path.arcToPoint(Offset(size.width - nipSize, radius),
          radius: Radius.circular(radius));

      path.lineTo(size.width - nipSize, size.height - sizeRatio * nipSize);

      path.lineTo(size.width - nipSize / sizeRatio, size.height - nipSize);

      path.quadraticBezierTo(size.width, size.height, size.width - nipSize,
          size.height - nipSize / sizeRatio);

      path.lineTo(size.width - nipSize, size.height - nipSize / sizeRatio);

      path.lineTo(size.width - sizeRatio * nipSize, size.height - nipSize);

      path.lineTo(radius, size.height - nipSize);

      path.arcToPoint(Offset(0, size.height - radius - nipSize),
          radius: Radius.circular(radius));

      path.lineTo(0, radius);
      path.arcToPoint(Offset(radius, 0), radius: Radius.circular(radius));
    } else {
      path.lineTo(size.width - radius, 0);
      path.arcToPoint(Offset(size.width, radius),
          radius: Radius.circular(radius));
      path.lineTo(size.width, size.height - radius - nipSize);
      path.arcToPoint(Offset(size.width - radius, size.height - nipSize),
          radius: Radius.circular(radius));

      path.lineTo(sizeRatio * nipSize, size.height - nipSize);

      path.lineTo(nipSize, size.height - nipSize / sizeRatio);

      path.quadraticBezierTo(
          0, size.height, nipSize / sizeRatio, size.height - nipSize);

      path.lineTo(nipSize / sizeRatio, size.height - nipSize);

      path.lineTo(nipSize, size.height - sizeRatio * nipSize);

      path.lineTo(nipSize, radius);
      path.arcToPoint(Offset(radius + nipSize, 0),
          radius: Radius.circular(radius));
    }

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

enum BubbleType { sendBubble, receiverBubble }
