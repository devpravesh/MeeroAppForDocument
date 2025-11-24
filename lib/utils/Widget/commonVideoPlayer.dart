import 'dart:io';

import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerView extends StatefulWidget {
  const VideoPlayerView({
    super.key,
    required this.url,
    required this.dataSourceType,
  });

  final String url;

  final DataSourceType dataSourceType;

  @override
  State<VideoPlayerView> createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView> {
  late VideoPlayerController _videoPlayerController;

  late ChewieController _chewieController;
  bool isLoading = true;
  bool isError = false;
  @override
  void initState() {
    super.initState();
    isError = false;
    switch (widget.dataSourceType) {
      case DataSourceType.asset:
        _videoPlayerController = VideoPlayerController.asset(widget.url);
        _videoPlayerController.addListener(() {
          if (_videoPlayerController.value.hasError) {
            isError = true;
            isLoading = false;
            setState(() {});
          }
        });
        break;
      case DataSourceType.network:
        _videoPlayerController =
            VideoPlayerController.networkUrl(Uri.parse(widget.url));
        _videoPlayerController.addListener(() {
          if (_videoPlayerController.value.hasError) {
            isError = true;
            isLoading = false;
            setState(() {});
          }
        });
        break;
      case DataSourceType.file:
        _videoPlayerController = VideoPlayerController.file(File(widget.url));
        _videoPlayerController.addListener(() {
          if (_videoPlayerController.value.hasError) {
            isError = true;
            isLoading = false;
            setState(() {});
          }
        });

        break;
      case DataSourceType.contentUri:
        _videoPlayerController =
            VideoPlayerController.contentUri(Uri.parse(widget.url));
        _videoPlayerController.addListener(() {
          if (_videoPlayerController.value.hasError) {
            isError = true;
            isLoading = false;
            setState(() {});
          }
        });

        break;
    }

    try {
      _videoPlayerController.initialize().then(
            (_) => setState(() {
              _chewieController = ChewieController(
                  videoPlayerController: _videoPlayerController,
                  aspectRatio: _videoPlayerController.value.aspectRatio
                  //16 / 9,
                  );
              isLoading = false;
            }),
          );
    } catch (error) {
      debugPrint(error.toString());
      isLoading = false;
      isError = true;
    }
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController.dispose();
    super.dispose();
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
          ? const Center(child: CircularProgressIndicator())
          : isError
              ? Center(
                  child: Label(label: 'invalidVideoFile'.tr),
                )
              : SizedBox(
                  height: Get.height,
                  width: Get.width,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AspectRatio(
                          aspectRatio: _videoPlayerController.value.aspectRatio,
                          //  16 / 9,
                          child: Chewie(controller: _chewieController),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }
}
