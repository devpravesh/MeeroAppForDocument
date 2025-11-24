import 'package:meerolink/FPO/Controller/brandVideoController.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Widget/commonVideoPlayer.dart';
import 'package:meerolink/utils/Widget/youtubePlayer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class CropVideoDetails extends StatefulWidget {
  const CropVideoDetails({super.key});

  @override
  State<CropVideoDetails> createState() => _CropVideoDetailsState();
}

class _CropVideoDetailsState extends State<CropVideoDetails> {
  final _controller = Get.find<BrandVideoController>();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.isCropDetailsLoading.value = true;
      _controller.getCropVideoDetails();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          iconTheme: const IconThemeData(color: Colors.white),
          backgroundColor: MLColors.blue,
          centerTitle: true,
          title: Label(
            label: 'brandingDetails'.tr,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        body: Obx(() {
          return _controller.isCropDetailsLoading.value
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : _controller.isCropDetailsLoadingError.value
                  ? const NoDataFound()
                  : _controller.brandVideoDetailsResponse == null
                      ? const NoDataFound()
                      : Container(
                          height: Get.height,
                          width: Get.width,
                          padding: const EdgeInsets.all(10),
                          child: _controller.brandVideoDetailsResponse!
                                      .brandVideo!.brandFilePath!.isEmpty &&
                                  _controller.brandVideoDetailsResponse!
                                      .brandVideo!.videoFilePath!.isEmpty &&
                                  _controller.brandVideoDetailsResponse!
                                      .brandVideo!.videoURL!.isEmpty
                              ? Center(
                                  child: Label(label: 'nodatafoundaddfirst'.tr),
                                )
                              : SingleChildScrollView(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _controller
                                              .brandVideoDetailsResponse!
                                              .brandVideo!
                                              .brandFilePath!
                                              .isNotEmpty
                                          ? Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Label(
                                                  label: 'brandingImage'.tr,
                                                  fontSize: 18,
                                                ),
                                                const SizedBox(
                                                  height: 10,
                                                ),
                                                Container(
                                                    height: Get.height * 0.25,
                                                    width: Get.width,
                                                    clipBehavior: Clip.hardEdge,
                                                    decoration:
                                                        const BoxDecoration(
                                                      borderRadius:
                                                          BorderRadius.all(
                                                              Radius.circular(
                                                                  15)),
                                                    ),
                                                    child: Image.network(
                                                      _controller
                                                          .brandVideoDetailsResponse!
                                                          .brandVideo!
                                                          .brandFilePath!,
                                                      fit: BoxFit.contain,
                                                      errorBuilder:
                                                          (BuildContext context,
                                                              Object error,
                                                              StackTrace?
                                                                  stackTrace) {
                                                        return const Center(
                                                          child: Icon(
                                                            Icons.error,
                                                            color: Colors.red,
                                                          ),
                                                        );
                                                      },
                                                    )),
                                              ],
                                            )
                                          : const SizedBox(),
                                      if (_controller
                                          .brandVideoDetailsResponse!
                                          .brandVideo!
                                          .videoFilePath!
                                          .isNotEmpty)
                                        Column(
                                          children: [
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                Get.to(VideoPlayerView(
                                                  url: _controller
                                                      .brandVideoDetailsResponse!
                                                      .brandVideo!
                                                      .videoFilePath!,
                                                  dataSourceType:
                                                      DataSourceType.network,
                                                ));
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                            Radius.circular(
                                                                15)),
                                                    border: Border.all(
                                                        color: MLColors.blue)),
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Label(
                                                          label:
                                                              'playVideo'.tr),
                                                      const Icon(
                                                        Icons.play_arrow,
                                                        color: MLColors.blue,
                                                      )
                                                    ]),
                                              ),
                                            ),
                                          ],
                                        ),
                                      if (_controller.brandVideoDetailsResponse!
                                          .brandVideo!.videoURL!.isNotEmpty)
                                        Column(
                                          children: [
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                Get.to(YoutubePlayerWidget(
                                                  isForSubmit: false,
                                                  youtubeLink: _controller
                                                      .brandVideoDetailsResponse!
                                                      .brandVideo!
                                                      .videoURL!,
                                                  type: 'FPO',
                                                ));
                                              },
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(10),
                                                decoration: BoxDecoration(
                                                    borderRadius:
                                                        const BorderRadius.all(
                                                            Radius.circular(
                                                                15)),
                                                    border: Border.all(
                                                        color: MLColors.blue)),
                                                child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Label(
                                                          label:
                                                              'playYouTubeVideo'
                                                                  .tr),
                                                      const Icon(
                                                        Icons.play_arrow,
                                                        color: MLColors.blue,
                                                      )
                                                    ]),
                                              ),
                                            ),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),
                        );
        }));
  }
}
