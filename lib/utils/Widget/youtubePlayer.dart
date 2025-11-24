import 'package:meerolink/FPO/Controller/brandVideoController.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/Farmer/Controller/farmer_controller.dart';
import 'package:meerolink/Farmer/services/farm_services.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YoutubePlayerWidget extends StatefulWidget {
  String youtubeLink;
  bool isForSubmit;
  String type;

  YoutubePlayerWidget(
      {super.key,
      required this.youtubeLink,
      required this.isForSubmit,
      required this.type});

  @override
  State<YoutubePlayerWidget> createState() => _YoutubePlayerWidgetState();
}

class _YoutubePlayerWidgetState extends State<YoutubePlayerWidget> {
  late YoutubePlayerController _controller;
  late String? videoId;
  late bool isError;
  late bool isLoading;
  late PlayerState _playerState;

  @override
  void initState() {
    isError = false;
    isLoading = true;
    try {
      videoId = YoutubePlayer.convertUrlToId(widget.youtubeLink);
      if (videoId == null) {
        isError = true;
        setState(() {});
      }
      _controller = YoutubePlayerController(
        initialVideoId: videoId ?? '',
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
        ),
      );

      isLoading = false;
      _playerState = PlayerState.unknown;
    } catch (error) {
      isLoading = false;
    }

    super.initState();
  }

  void listener() {
    debugPrint('Player status is ${_playerState.toString()}');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: isError ? Colors.white : Colors.black,
      appBar: AppBar(
        backgroundColor: MLColors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : isError
              ? Center(
                  child: Label(label: 'invalidYoutubeLink'.tr),
                )
              : Container(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      YoutubePlayer(
                        controller: _controller,
                        showVideoProgressIndicator: true,
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      if (widget.isForSubmit == true)
                        SizedBox(
                          width: Get.width,
                          child: MLButton(
                            onTap: () {
                              if (widget.type == 'Farmer') {
                                var controller = Get.find<FarmerController>();

                                FarmServices().uploadFarmBlockVideo(
                                    controller.farmblockId,
                                    "",
                                    "",
                                    "VideoLink",
                                    widget.youtubeLink);
                              } else {
                                var controller =
                                    Get.find<BrandVideoController>();
                                controller.uploadCropLevelVideo(
                                    option: "VideoLink");
                              }
                            },
                            text: 'submit'.tr,
                          ),
                        )
                    ],
                  ),
                ),
    );
  }
}

class YouTubeVideoWidget extends StatefulWidget {
  final String videoUrl;

  const YouTubeVideoWidget({
    super.key,
    required this.videoUrl,
  });

  @override
  State<YouTubeVideoWidget> createState() => _YouTubeVideoWidgetState();
}

class _YouTubeVideoWidgetState extends State<YouTubeVideoWidget> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();

    final videoId = YoutubePlayer.convertUrlToId(widget.videoUrl);

    _controller = YoutubePlayerController(
      initialVideoId: videoId ?? '',
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayer(
      controller: _controller,
      showVideoProgressIndicator: true,
      progressIndicatorColor: Colors.red,
    );
  }
}
