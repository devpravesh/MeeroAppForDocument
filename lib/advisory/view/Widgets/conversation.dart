import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:meerolink/Utils/colors.dart';

import '../../../../lib copy/Utils/network_service/network_client.dart';
import '../advisory_details.dart';

class MessageBubble extends StatelessWidget {
  final String senderType;
  final String message;
  final List<String>? imageUrls;
  final String? date;
  final bool imageDownloadable;

  const MessageBubble(
      {super.key,
      required this.senderType,
      required this.message,
      this.imageUrls,
      this.imageDownloadable = false,
      this.date});

  @override
  Widget build(BuildContext context) {
    bool isAgronomist = senderType == "Response By Agronomist";

    return Column(
      crossAxisAlignment:
          !isAgronomist ? CrossAxisAlignment.start : CrossAxisAlignment.start,
      children: [
        const SizedBox(
          height: 10,
        ),
        SizedBox(
          // width: Get.width * 0.75,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAgronomist
                    ? !imageDownloadable
                        ? "you".tr
                        : "agronomist".tr
                    : "FarmerResponse".tr,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: !isAgronomist ? Colors.blue : Colors.green,
                ),
              ),
              if (date != null)
                Text(
                  date!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        ),
        PhysicalShape(
          color: !isAgronomist ? Colors.blue.shade100 : Colors.green.shade100,
          clipper: ChatBubbleClipper(
              type: !isAgronomist
                  ? BubbleType.receiverBubble
                  : BubbleType.sendBubble),
          child: Container(
              width: Get.width,
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(10),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(message),
                    if (imageUrls != null) const SizedBox(height: 10),
                    if (imageUrls != null)
                      NetworkImageWidget(
                        imageUrls: imageUrls!,
                        isDownloadable: imageDownloadable,
                      ),
                  ])),
        ),
      ],
    );
  }
}

class AudioMessageBubble extends StatelessWidget {
  final String senderType;
  final bool playingAudio;
  final VoidCallback playRecording;
  final VoidCallback pauseRecording;
  final List<String>? imageUrls;
  final String? date;
  final bool imageDownloadable;

  const AudioMessageBubble(
      {super.key,
      required this.senderType,
      required this.playingAudio,
      required this.playRecording,
      required this.pauseRecording,
      this.imageDownloadable = false,
      this.imageUrls,
      this.date});

  @override
  Widget build(BuildContext context) {
    bool isAgronomist = senderType == "Response By Agronomist";

    return Column(
      crossAxisAlignment:
          isAgronomist ? CrossAxisAlignment.start : CrossAxisAlignment.start,
      children: [
        SizedBox(
          // width: Get.width * 0.75,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isAgronomist ? "agronomist".tr : "FarmerResponse".tr,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: !isAgronomist ? Colors.blue : Colors.green,
                ),
              ),
              if (date != null)
                Text(
                  date!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        ),
        PhysicalShape(
          color: !isAgronomist ? Colors.blue.shade100 : Colors.green.shade100,
          clipper: ChatBubbleClipper(
              type: !isAgronomist
                  ? BubbleType.receiverBubble
                  : BubbleType.sendBubble),
          child: Container(
            width: Get.width,
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: playingAudio
                          ? const Icon(Icons.pause_circle,
                              color: Colors.green, size: 30)
                          : const Icon(Icons.play_circle,
                              color: Colors.green, size: 30),
                      onPressed: playingAudio ? pauseRecording : playRecording,
                    ),
                    Expanded(
                      child: Text(
                        'playRecording'.tr,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (imageUrls != null) const SizedBox(height: 10),
                if (imageUrls != null)
                  NetworkImageWidget(
                    imageUrls: imageUrls!,
                    isDownloadable: imageDownloadable,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class NetworkImageWidget extends StatelessWidget {
  final List<String> imageUrls;
  bool isDownloadable;

  NetworkImageWidget({
    super.key,
    required this.imageUrls,
    this.isDownloadable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      // spacing: 10,
      children: imageUrls.map((url) {
        return GestureDetector(
          onTap: () {
            Get.to(() => ViewImageInFullScreen(url: url, tag: "conversation"));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 90,
                height: 90,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.broken_image,
                            color: Colors.grey);
                      },
                      loadingBuilder: (BuildContext context, Widget child,
                          ImageChunkEvent? loadingProgress) {
                        if (loadingProgress == null) {
                          return child; // Image loaded successfully
                        }
                        return Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (isDownloadable)
                GestureDetector(
                  onTap: () async {
                    await NetworkClient().downloadImage(url);
                  },
                  child: const Icon(
                    Icons.download, // Download icon
                    color: knewTextColor,
                    size: 20,
                  ),
                ),

              // ),
            ],
          ),
        );
      }).toList(),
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
