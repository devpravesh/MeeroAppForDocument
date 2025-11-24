import 'dart:io';

import 'package:meerolink/FPO/Controller/brandVideoController.dart';
import 'package:meerolink/FPO/uploadVideoForCrop/upload_video_details.dart';
import 'package:meerolink/FPO/widgets/label.dart';
import 'package:meerolink/utils/Widget/button.dart';
import 'package:meerolink/utils/Widget/commonVideoPlayer.dart';
import 'package:meerolink/utils/Widget/youtubePlayer.dart';
import 'package:meerolink/utils/colors.dart';
import 'package:meerolink/utils/constants.dart';
import 'package:meerolink/utils/noDataFound.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

class UploadBranding extends StatefulWidget {
  const UploadBranding({super.key});

  @override
  State<UploadBranding> createState() => _UploadBrandingState();
}

class _UploadBrandingState extends State<UploadBranding> {
  final _controller = Get.put(BrandVideoController());

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.initVariables();
      _controller.isLoading.value = true;
      _controller.getCropBrandVideoList();
      // Add Your Code here.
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
            label: 'uploadBrandingVideo'.tr,
            fontSize: 20,
            color: Colors.white,
          ),
        ),
        body: Obx(() {
          return _controller.isLoading.value
              ? const Center(child: CircularProgressIndicator())
              : _controller.isError.value
                  ? const NoDataFound()
                  : Container(
                      height: Get.height,
                      width: Get.width,
                      padding: const EdgeInsets.all(10),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            height: 30,
                            color: Colors.green,
                            child: Row(
                              children: [
                                Expanded(
                                    flex: 2,
                                    child: Text(
                                      'cropName'.tr,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                      textAlign: TextAlign.center,
                                    )),
                                Expanded(
                                    child: Text(
                                  'video'.tr,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                )),
                                Expanded(
                                    child: Text(
                                  'view'.tr,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                )),
                                Expanded(
                                    child: Text(
                                  'edit'.tr,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                )),
                              ],
                            ),
                          ),
                          Expanded(
                              child: Container(
                                  decoration: const BoxDecoration(
                                      color: Colors.white,
                                      border: Border(
                                        left: BorderSide(
                                          color: Colors.grey,
                                        ),
                                        right: BorderSide(
                                          color: Colors.grey,
                                        ),
                                        bottom: BorderSide(
                                          color: Colors.grey,
                                        ),
                                      )),
                                  child: _controller.cropBrandVideoList.isEmpty
                                      ? Center(
                                          child: Label(label: 'noDataFound'.tr),
                                        )
                                      : ListView.separated(
                                          padding:
                                              const EdgeInsets.only(top: 10),
                                          shrinkWrap: true,
                                          itemBuilder: (context, index) {
                                            return Row(
                                              children: [
                                                Expanded(
                                                    flex: 2,
                                                    child: Label(
                                                        label: _controller
                                                                .cropBrandVideoList[
                                                                    index]
                                                                .cropName ??
                                                            'NA',
                                                        textAlign:
                                                            TextAlign.center)),
                                                Expanded(
                                                    child: _controller
                                                                .cropBrandVideoList[
                                                                    index]
                                                                .isUploaded ==
                                                            0
                                                        ? const Align(
                                                            alignment: Alignment
                                                                .center,
                                                            child: Icon(
                                                              Icons.cancel,
                                                              color: Colors.red,
                                                            ),
                                                          )
                                                        : const Align(
                                                            alignment: Alignment
                                                                .center,
                                                            child: Icon(
                                                              Icons.check,
                                                              color:
                                                                  Colors.green,
                                                            ),
                                                          )),
                                                Expanded(
                                                    child: GestureDetector(
                                                  onTap: () {
                                                    _controller.cropId =
                                                        _controller
                                                            .cropBrandVideoList[
                                                                index]
                                                            .cropId;
                                                    Get.to(
                                                        const CropVideoDetails());
                                                  },
                                                  child: const Icon(
                                                      Icons.visibility),
                                                )),
                                                Expanded(
                                                    child: GestureDetector(
                                                        onTap: () {
                                                          _controller.cropId =
                                                              _controller
                                                                  .cropBrandVideoList[
                                                                      index]
                                                                  .cropId;
                                                          showSheet();
                                                        },
                                                        child: const Icon(
                                                            Icons.edit)))
                                              ],
                                            );
                                          },
                                          separatorBuilder: (context, index) =>
                                              const Divider(),
                                          itemCount: _controller
                                              .cropBrandVideoList.length)))
                        ],
                      ),
                    );
        }));
  }

  showSheet() {
    showModalBottomSheet(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(15.0),
          ),
        ),
        isScrollControlled: true,
        context: context,
        builder: (context) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom),
            child: Wrap(
              children: [
                StatefulBuilder(builder: (context, setState) {
                  return SingleChildScrollView(
                    child: SafeArea(
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        width: Get.width,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 10),
                              child: Row(
                                children: [
                                  Label(
                                    label: 'selectVideo'.tr,
                                    fontSize: 14,
                                  ),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _controller.switchValue
                                                      .value = false;
                                                  _controller.linkController
                                                      .clear();
                                                });
                                              },
                                              child: Label(
                                                  label: 'file'.tr,
                                                  fontSize: 14)),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          CupertinoSwitch(
                                            thumbColor: knewTextColor,
                                            trackColor: const Color.fromRGBO(
                                                214, 227, 255, 1),
                                            activeColor: const Color.fromRGBO(
                                                214, 227, 255, 1),
                                            value:
                                                _controller.switchValue.value,
                                            onChanged: (value) {
                                              setState(() {
                                                _controller.switchValue.value =
                                                    value;
                                              });
                                            },
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  _controller
                                                      .switchValue.value = true;
                                                  _controller.videoFile = null;
                                                  _controller
                                                      .videoFileController
                                                      .clear();
                                                });
                                              },
                                              child: Label(
                                                  label: 'youtubeLink'.tr,
                                                  fontSize: 14)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            _controller.switchValue.value == false
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "* Video size should be below 20 MB.\n* It should be MP4."
                                            .tr,
                                        style:
                                            const TextStyle(color: Colors.red),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      GestureDetector(
                                        onTap: () async {
                                          await _pickVideo();
                                          setState(() {});
                                        },
                                        child: SizedBox(
                                          width: Get.width * 4,
                                          child: TextFormField(
                                            enabled: false,
                                            controller:
                                                _controller.videoFileController,
                                            readOnly: true,
                                            decoration: InputDecoration(
                                              suffixIcon: const Icon(
                                                Icons.arrow_forward,
                                                color: Colors.black,
                                              ),
                                              contentPadding:
                                                  const EdgeInsets.all(10),
                                              // floatingLabelBehavior:
                                              //     FloatingLabelBehavior.always,
                                              border: blueOutlineinputborder(),
                                              errorBorder:
                                                  blueOutlineinputborder(),
                                              enabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedBorder:
                                                  blueOutlineinputborder(),
                                              disabledBorder:
                                                  blueOutlineinputborder(),
                                              focusedErrorBorder:
                                                  blueOutlineinputborder(),
                                              label: Label(
                                                label: 'selectVideoFile'.tr,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    children: [
                                      TextFormField(
                                        controller: _controller.linkController,
                                        onChanged: (value) {
                                          if (value.isEmpty) {
                                            setState(() {});
                                          }
                                        },
                                        decoration: InputDecoration(
                                          isDense: true,
                                          floatingLabelBehavior:
                                              FloatingLabelBehavior.always,
                                          border: blueOutlineinputborder(),
                                          errorBorder: blueOutlineinputborder(),
                                          enabledBorder:
                                              blueOutlineinputborder(),
                                          focusedBorder:
                                              blueOutlineinputborder(),
                                          disabledBorder:
                                              blueOutlineinputborder(),
                                          focusedErrorBorder:
                                              blueOutlineinputborder(),
                                          label: Label(
                                              label: 'enterYoutubeLink'.tr),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      SizedBox(
                                        width: Get.width,
                                        child: MLButton(
                                          onTap: () {
                                            if (_controller
                                                .linkController.text.isEmpty) {
                                              Fluttertoast.showToast(
                                                  msg: 'enterlink'.tr);
                                            } else {
                                              Get.to(YoutubePlayerWidget(
                                                youtubeLink: _controller
                                                    .linkController.text
                                                    .trim(),
                                                isForSubmit: true,
                                                type: 'FPO',
                                              ));
                                            }
                                          },
                                          text: 'validate'.tr,
                                        ),
                                      )
                                    ],
                                  ),
                            if (_controller.videoFile != null)
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  GestureDetector(
                                      onTap: () {
                                        Get.to(VideoPlayerView(
                                          dataSourceType: DataSourceType.file,
                                          url: _controller.videoFile!.path,
                                        ));
                                      },
                                      child: Label(
                                        label: 'preview'.tr,
                                        fontWeight: FontWeight.w600,
                                        color: MLColors.blue,
                                      )),
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  SizedBox(
                                      width: Get.width,
                                      child: Obx(
                                        () {
                                          return _controller
                                                  .isButtonLoading.value
                                              ? const Center(
                                                  child:
                                                      CircularProgressIndicator())
                                              : MLButton(
                                                  onTap: () {
                                                    _controller.isButtonLoading
                                                        .value = true;
                                                    _controller
                                                        .uploadCropLevelVideo(
                                                            option:
                                                                "VideoUpload");
                                                  },
                                                  text: 'submit'.tr,
                                                );
                                        },
                                      ))
                                ],
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                })
              ],
            ),
          );
        });
  }

  Future<void> _pickVideo() async {
    var maxImageSize = 10 * 1024 * 1024;
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowCompression: false,
      allowedExtensions: ['mp4'],
      type: FileType.custom,
    );

    if (result != null) {
      _controller.videoFileData = result.files.first;
      if (_controller.videoFileData.extension == 'mp4') {
        if (_controller.videoFileData.size <= maxImageSize) {
          File file = File(result.files.single.path!);
          _controller.videoFile = file;
          _controller.videoFileController.text = file.path;

          // FarmServices()
          //     .uploadFarmBlockVideo(widget.farmblockId, file, fileData.name);
        } else {
          Fluttertoast.showToast(msg: "VideoSizeExceedsLimit".tr);
        }
      } else {
        Fluttertoast.showToast(
            msg: "Invalid_video_format_Please_select_an_MP4_file".tr);
      }
    } else {
      Fluttertoast.showToast(msg: "Please_choose_a_video".tr);
    }
  }
}
